-- The whole AddOn, loaded as the game loads it, driven through its windows: the editor, its
-- toolbar and popups, saving, scopes, pinned notes, links, and slash commands. The saved
-- variables it ends with are handed to test_reload.lua, as a /reload would.

local eq, ok = T.eq, T.ok
local Notes, E, V, M = ns.Notes, ns.Editor, ns.Viewer, ns.Markup

local function click(button) MOCK.FireScript(button, "OnClick", "LeftButton") end

-- the buttons in a frame, by their label
local function buttons(parent)
  local out = {}
  for _, w in ipairs(MOCK.widgets) do
    if w._kind == "Button" and w._parent == parent and w.label then out[w.label:GetText()] = w end
  end
  return out
end

local function children(parent, kind)
  local out = {}
  for _, w in ipairs(MOCK.widgets) do
    if w._parent == parent and (not kind or w._kind == kind) then out[#out + 1] = w end
  end
  return out
end

local function ctrl(key, target)
  MOCK.keys.ctrl = true
  MOCK.FireScript(target or E.editor.editBox, "OnKeyDown", key)
  MOCK.keys.ctrl = false
end

local function selection(ed)
  local eb = ed.editBox
  local s, e = eb._hs, eb._he
  if not s then return "" end
  return ed:GetText():sub(M.ToPlain(ed.display, s) + 1, M.ToPlain(ed.display, e, true))
end

T.test("loading and logging in", function()
  ok(ns.LSHM and ns.LSHM.minor >= 5, "the library embedded in Libs loaded (hard_breaks is minor 5)")
  MOCK.Fire("ADDON_LOADED", "MarkdownNotepad")
  MOCK.Fire("PLAYER_LOGIN")
  ok(ns.db and ns.charDB, "the saved variables are set up")
  eq(ns.playerKey, "Tester-TestRealm")
  local welcome = Notes:FindByTitle("Welcome to Markdown Notepad")
  ok(welcome, "the welcome note is made")
  eq(welcome.scope, "account")
  if ns.LSHM then ok(M.shortcodes[":check:"], "the library's shortcodes are known") end

  eq(ns.fullVersion, TOC_METADATA.Version .. "-" .. TOC_METADATA["X-ReleaseType"], "the version, with its release type")
  ok(not MarkdownNotepadNews, "the news waits out the login sequence")
  MOCK.Tick(0)
  MOCK.Tick(1.1)
  ok(MarkdownNotepadNews and MarkdownNotepadNews:IsShown(), "then shows what's new in a version not seen yet")
  eq(ns.db.news.lastUpdate, ns.fullVersion, "and marks it seen")
  ns.News:Hide()
end)

T.test("the editor opens on the welcome note", function()
  SlashCmdList.MARKDOWNNOTEPAD("")
  ok(E.frame:IsShown(), "it's shown")
  MOCK.FireAll("OnSizeChanged", 500, 400)
  MOCK.Tick(0.5)
  eq(E.titleBox:GetText(), "Welcome to Markdown Notepad")
  ok(E.editor:GetText():find("# Welcome", 1, true), "its text is in the editor")
  ok(not E.dirty, "nothing to save")
  ok(E.editor.gutter:GetText():find("^1\n2\n"), "the lines are numbered")
  -- (SimpleHTML has no GetText; the mock keeps what was set)
  if ns.LSHM then ok(E.previewHTML._text:find("<h1>", 1, true), "the preview is rendered") end
  ok(E.rows[1] and E.rows[1]:IsShown(), "the note list is filled")
  SlashCmdList.MARKDOWNNOTEPAD("")
  ok(not E.frame:IsShown(), "/mdn hides it again")
  ns:ToggleEditor()
  ok(E.frame:IsShown(), "and the key binding shows it")
  eq(ns.settings.autosave, true, "autosave is on at first")
  -- the tests up to "autosave" save by hand
  ns.settings.autosave = false
end)

T.test("writing and saving a note", function()
  E:NewNote()
  eq(E.editor:GetText(), "")
  E.titleBox:SetText("Raid Plan")
  MOCK.FireScript(E.titleBox, "OnTextChanged", true)
  ok(E.dirty, "a title is a change")
  local eb = E.editor.editBox
  eb:SetFocus()
  MOCK.Type(eb, "# Raid\n- tank: |cff check\nheal")
  MOCK.Tick(0.5)
  ok(E.dirty, "typing is a change")
  ok(E.statusText:GetText():find("Unsaved", 1, true), "the status says so")
  ctrl("S")
  ok(not E.dirty, "Ctrl-S saves")
  local note = Notes:FindByTitle("Raid Plan")
  ok(note, "the note is saved")
  eq(note.text, "# Raid\n- tank: |cff check\n- heal")
  eq(E.current.id, note.id)
end)

T.test("every toolbar button", function()
  local ed = E.editor
  local eb = ed.editBox
  for _, item in ipairs(E.toolItems) do
    if item.button then
      ed:SetText("one two three\nfour")
      eb:SetFocus()
      eb:SetCursorPosition(4)
      eb:HighlightText(4, 7)
      click(item.button)
      local label = item.button.label:GetText()
      if label == "Icons ▾" then
        ok(E.iconPopup:IsShown(), "the icons popup opens")
        local icons = children(E.iconPopup, "Button")
        ok(#icons >= 18, "with the raid icons and shortcodes")
        click(icons[1])
        ok(ed:GetText():find("{rt1}", 1, true), "an icon inserts its code")
        ok(not E.iconPopup:IsShown(), "and closes the popup")
      elseif label == "More ▾" then
        ok(E.morePopup:IsShown(), "the more popup opens")
        for i, b in ipairs(children(E.morePopup, "Button")) do
          ed:SetText("word")
          eb:SetCursorPosition(4)
          if not E.morePopup:IsShown() then click(item.button) end
          click(b)
          ok(ed:GetText() ~= "word", "more item " .. i .. " changes the text")
        end
      else
        ok(ed:GetText() ~= "one two three\nfour", label .. " changes the text")
      end
    end
  end
  -- the image button selects the texture path to change
  local img
  for _, item in ipairs(E.toolItems) do
    if item.button and item.button.label:GetText() == "Img" then img = item.button end
  end
  ed:SetText("")
  eb:SetCursorPosition(0)
  click(img)
  eq(selection(ed), "Interface\\\\Icons\\\\INV_Misc_QuestionMark")
  -- bold, with its shortcut
  ed:SetText("make this bold")
  eb:SetCursorPosition(10)
  eb:HighlightText(10, 14)
  ctrl("B")
  eq(ed:GetText(), "make this **bold**")
  eq(selection(ed), "bold")
  ctrl("Z")
  eq(ed:GetText(), "make this bold", "Ctrl-Z")
  ctrl("Y")
  eq(ed:GetText(), "make this **bold**", "Ctrl-Y")
  E:LayoutToolbar()
end)

T.test("unsaved changes are asked about", function()
  local raid = Notes:FindByTitle("Raid Plan")
  local welcome = Notes:FindByTitle("Welcome to Markdown Notepad")
  E:LoadNote(raid.id)
  local eb = E.editor.editBox
  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " more")
  ok(E.dirty)
  E:RequestLoad(welcome.id)
  ok(MOCK.popup and MOCK.popup.which == "MARKDOWNNOTEPAD_UNSAVED", "it asks")
  eq(MOCK.popup.text_arg1, "Raid Plan")
  MOCK.ClickPopup(3)
  eq(E.current.id, welcome.id, "Don't Save opens the other note")
  eq(raid.text, "# Raid\n- tank: |cff check\n- heal", "and leaves the first as it was")

  E:LoadNote(raid.id)
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " more")
  E:RequestLoad(welcome.id)
  MOCK.ClickPopup(1)
  eq(raid.text, "# Raid\n- tank: |cff check\n- heal more", "Save saves it first")
  eq(E.current.id, welcome.id)

  E:LoadNote(raid.id)
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, "x")
  E:RequestLoad(welcome.id)
  MOCK.ClickPopup(2)
  eq(E.current.id, raid.id, "Cancel stays")
  E:Save()
end)

T.test("account and character notes", function()
  E:NewNote()
  E.titleBox:SetText("Mage things")
  E:ToggleScope()
  ok(E.scopeButton.label:GetText():find("Tester", 1, true), "the scope button names the character")
  E:Save()
  local mine = Notes:FindByTitle("Mage things")
  eq(mine.scope, "character")
  eq(mine.owner, "Tester-TestRealm")
  local alt = Notes:Create("Alt note", "x", "character")
  alt.owner = "Alt-TestRealm"
  local groups = Notes:Groups()
  eq(groups[1].key, "account")
  eq(groups[2].notes[1].title, "Mage things")
  eq(groups[3].children[1].owner, "Alt-TestRealm")
  eq(Notes:FindByTitle("alt NOTE").id, alt.id, "titles are found ignoring case")
  E:RefreshList()
  -- expand Other characters, then filter
  for _, row in ipairs(E.rows) do
    if row:IsShown() and row.key == "others" then click(row) end
  end
  local found
  for _, row in ipairs(E.rows) do
    if row:IsShown() and row.note == alt then found = true end
  end
  ok(found, "another character's notes are listed")
  E.filter = "mage"
  E:RefreshList()
  local shown = 0
  for _, row in ipairs(E.rows) do if row:IsShown() and row.note then shown = shown + 1 end end
  eq(shown, 1, "the search filters the list")
  E.filter = nil
  E:RefreshList()
  E:ToggleScope()
  E:Save()
  eq(mine.scope, "account")
  eq(mine.owner, nil)
end)

T.test("saving a copy", function()
  local original = Notes:FindByTitle("Mage things")
  local savedText = original.text
  E:LoadNote(original.id)
  local copyButton = buttons(E.header)["Save Copy"]
  ok(copyButton:IsEnabled(), "a saved note can be copied")
  local eb = E.editor.editBox
  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, "only in the copy")
  ok(E.dirty)
  click(copyButton)

  local copy = Notes:FindByTitle("Mage things (copy)")
  ok(copy, "the copy is saved")
  eq(copy.text, savedText .. "only in the copy", "with the changes that weren't saved")
  eq(original.text, savedText, "the original keeps what it had at its last save")
  eq(copy.scope, original.scope, "in the same scope")
  eq(E.current.id, copy.id, "the editor moves to the copy")
  ok(not E.dirty, "which has nothing left to save")
  ok(E.titleBox:HasFocus() and E.titleBox._hs == 0, "its title is selected, to rename it")

  -- copying a copy counts on from the same title
  MOCK.keys.shift = true
  ctrl("S")
  MOCK.keys.shift = false
  local second = Notes:FindByTitle("Mage things (copy 2)")
  ok(second, "Ctrl-Shift-S saves another copy, numbered")
  eq(E.current.id, second.id)
  eq(Notes:CopyTitle("Mage things (copy 2)"), "Mage things (copy 3)")
  -- and Ctrl-Shift-S works in the title box too
  MOCK.keys.shift = true
  ctrl("S", E.titleBox)
  MOCK.keys.shift = false
  ok(Notes:FindByTitle("Mage things (copy 3)"), "from the title box too")

  E:NewNote()
  ok(not copyButton:IsEnabled(), "a note that was never saved can't be copied")
  for _, title in ipairs({ "Mage things (copy)", "Mage things (copy 2)", "Mage things (copy 3)" }) do
    Notes:Delete(Notes:FindByTitle(title).id)
  end
end)

T.test("pinning a note", function()
  local raid = Notes:FindByTitle("Raid Plan")
  E:LoadNote(raid.id)
  click(E.pinButton)
  ok(V:IsOpen(raid.id), "Pin opens it")
  eq(E.pinButton.label:GetText(), "Unpin")
  eq(ns.charDB.viewers[raid.id].open, true, "and it's remembered")
  local f = V:Open(raid.id)
  MOCK.FireAll("OnSizeChanged", 300, 200)
  MOCK.Tick()
  if ns.LSHM then ok(f.html._text:find("<h1>", 1, true), "it shows the note") end

  -- unlocked, it's a window like any other
  ok(f.bar:IsShown(), "unlocked, its title bar shows without the mouse over it")
  ok(f.grip:IsShown(), "and so does its size grip")
  eq(f:IsMouseEnabled(), true, "it takes the mouse")
  eq(select(5, f.scroll:GetPoint(1)), -28, "and the note starts below the bar")
  MOCK.mouseOver = f
  MOCK.Tick()
  ok(f.bar:IsShown() and not f.hint:IsShown(), "the mouse over it changes nothing")

  -- the padlock locks it: clicks go through it, until Alt is held over it
  local lock = f.lockButton
  ok(not lock.active and lock.icon._desat, "a gray padlock while it's unlocked")
  click(lock)
  eq(f.state.locked, true, "the padlock locks it")
  ok(lock.active and not lock.icon._desat, "and turns gold")
  eq(lock.tipTitle, "Unlock")
  MOCK.Tick()
  ok(not f.bar:IsShown(), "locked, the title bar goes")
  ok(not f.grip:IsShown(), "and the size grip")
  eq(f:IsMouseEnabled(), false, "and clicks go through it")
  ok(f.scroll:IsMouseWheelEnabled(), "but the mouse wheel still scrolls it")
  eq(select(5, f.scroll:GetPoint(1)), -8, "and the note has the bar's space")
  -- it doesn't take the mouse, so the mock doesn't count it as under the mouse (the worst the
  -- game might do); it's found under the cursor by position
  MOCK.mouseOver = nil
  MOCK.cursorPos = { 100, 100 }
  MOCK.Tick()
  ok(f.hint:IsShown(), "with the cursor over it, it says to hold Alt")
  MOCK.keys.alt = true
  MOCK.Tick()
  ok(f.bar:IsShown(), "holding Alt shows the title bar")
  eq(f:IsMouseEnabled(), true, "and the window takes the mouse")
  ok(not f.hint:IsShown(), "without the hint")
  click(lock)
  eq(f.state.locked, nil, "so its padlock can unlock it")
  MOCK.keys.alt = false
  MOCK.Tick()
  ok(f.bar:IsShown(), "unlocked again, the bar stays without Alt")
  eq(f:IsMouseEnabled(), true)
  MOCK.cursorPos = nil
  MOCK.mouseOver = f

  -- its settings
  local b = buttons(f.bar)
  click(b["≡"])
  ok(V.settingsPopup:IsShown(), "the settings open")
  local sliders = {}
  for _, w in ipairs(MOCK.widgets) do
    if w._kind == "Slider" and w._parent and w._parent._parent == V.settingsPopup then sliders[#sliders + 1] = w end
  end
  sliders[1]:SetValue(0.2)
  eq(f.state.bgAlpha, 0.2, "the background opacity slider")
  local checks = children(V.settingsPopup, "Button")
  eq(#checks, 2, "fade, and lock in place")
  for _, check in ipairs(checks) do click(check) end
  eq(f.state.fade, true)
  eq(f.state.locked, true, "the check box locks it too")
  ok(lock.active, "and the padlock agrees")
  V.settingsPopup:Hide()
  MOCK.mouseOver = nil
  for _ = 1, 40 do MOCK.Tick(0.05) end
  ok(f:GetAlpha() < 0.35, "it fades when the mouse leaves")
  MOCK.cursorPos = { 100, 100 }
  for _ = 1, 40 do MOCK.Tick(0.05) end
  ok(f:GetAlpha() > 0.95, "and comes back with the cursor over it, though it's locked")
  MOCK.cursorPos = nil

  -- the ways back that don't need the window under the mouse
  MOCK.FireScript(E.pinButton, "OnClick", "RightButton")
  ok(V.settingsPopup:IsShown() and V.settingsPopup.viewer == f, "right-clicking Unpin opens the window's settings")
  ok(V:IsOpen(raid.id), "without unpinning it")
  V.settingsPopup:Hide()
  SlashCmdList.MARKDOWNNOTEPAD("unlock")
  eq(f.state.locked, nil, "/mdn unlock unlocks it")
  MOCK.Tick()
  eq(f:IsMouseEnabled(), true, "so it takes the mouse again")
  ok(f.bar:IsShown(), "with its title bar")

  -- saving the note shows the new text
  E.editor:SetText("# Changed")
  E:Save()
  eq(f.text, "# Changed", "the pinned note shows the saved text")

  click(b["Edit"])
  eq(E.current.id, raid.id, "Edit opens it in the editor")
  click(b["×"])
  ok(not V:IsOpen(raid.id), "× unpins it")
  eq(ns.charDB.viewers[raid.id].open, nil)
  eq(E.pinButton.label:GetText(), "Pin")
end)

T.test("a window saved as click-through comes back locked", function()
  local welcome = Notes:FindByTitle("Welcome to Markdown Notepad")
  ns.charDB.viewers[welcome.id] = { clickThrough = true }
  local f = V:Open(welcome.id)
  eq(f.state.locked, true)
  eq(f.state.clickThrough, nil)
  V:Close(welcome.id)
  ns.charDB.viewers[welcome.id] = nil
end)

T.test("links", function()
  local html = E.previewHTML
  ns.Render.OnHyperlinkClick(html, "note:Raid Plan", "Raid Plan")
  ok(V:IsOpen(Notes:FindByTitle("Raid Plan").id), "a note: link pins that note")
  ns.Render.OnHyperlinkClick(html, "note:No Such Note", "x")
  ok(MOCK.printed[#MOCK.printed]:find("No note is titled", 1, true), "an unknown note says so")
  ns.Render.OnHyperlinkClick(html, "https://example.org", "Example")
  eq(MOCK.popup.which, "MARKDOWNNOTEPAD_URL")
  eq(MOCK.popup.editBox:GetText(), "https://example.org", "the url is shown to copy")
  ns.Render.OnHyperlinkEnter(html, "spell:133")
  ns.Render.OnHyperlinkEnter(html, "note:Raid Plan")
  ns.Render.OnHyperlinkEnter(html, "note:Nope")
  ns.Render.OnHyperlinkLeave()
  V:CloseAll()

  -- shift-clicking a spell while typing links it
  local ed = E.editor
  ed:SetText("Cast ")
  ed.editBox:SetFocus()
  ed.editBox:SetCursorPosition(5)
  ChatFrameUtil.InsertLink("|cff71d5ff|Hspell:133:0|h[Fireball]|h|r")
  eq(ed:GetText(), "Cast [Fireball](spell:133)")
  -- and dropping an item on the editor does too
  MOCK.cursorInfo = { "item", 6948, "|cffffffff|Hitem:6948::::|h[Hearthstone]|h|r" }
  ed:OnReceiveDrag()
  eq(ed:GetText(), "Cast [Fireball](spell:133)[Hearthstone](item:6948)")
  eq(MOCK.cursorInfo, nil, "the cursor is cleared")
end)

T.test("settings", function()
  E:ToggleSettings(E.sidebarToggle)
  local p = E.settingsPopup
  ok(p:IsShown())
  for _, check in ipairs(children(p, "Button")) do click(check) end
  eq(ns.settings.highlight, false, "coloring off")
  eq(ns.settings.lineNumbers, false, "line numbers off")
  eq(ns.settings.newNoteScope, "character")
  eq(ns.settings.keepLineBreaks, false, "line breaks as in Markdown")
  eq(ns.settings.autosave, true, "autosave on")
  eq(E.editor.display, M.Escape(E.editor:GetText()), "uncolored, the display is only escaped")
  ok(not E.editor.gutter:IsShown(), "no line numbers")
  for _, check in ipairs(children(p, "Button")) do click(check) end
  eq(ns.settings.highlight, true)
  eq(ns.settings.keepLineBreaks, true)
  eq(ns.settings.autosave, false)
  for _, w in ipairs(MOCK.widgets) do
    if w._kind == "Slider" and w._parent and w._parent._parent == p then w:SetValue(16) end
  end
  eq(ns.settings.editorFontSize, 16)
  eq(ns.settings.renderFontSize, 16)
  p:Hide()
  E:SetPreviewShown(false)
  E:SetPreviewShown(true)
  E:SetSidebarShown(false)
  E:SetSidebarShown(true)
  ns.settings.newNoteScope = "account"
end)

T.test("notes keep their line breaks", function()
  local R, html = ns.Render, E.previewHTML
  R:SetMarkdown(html, "Step 1 is Westfall.\nStep 2 is the Barrens.\n\nAt 3c/3d, jump.")
  ok(html._text:find("Westfall.<br/>Step 2", 1, true), "each line on its own line")
  ok(html._text:find("Barrens.</p><br />", 1, true), "and an empty line after the paragraph")
  ns.settings.keepLineBreaks = false
  R:RenderAll()
  ok(not html._text:find("<br", 1, true), "with the setting off, lines join as in Markdown")
  ns.settings.keepLineBreaks = true
  R:RenderAll()
  ok(html._text:find("Westfall.<br/>Step 2", 1, true), "and on again")
  -- the news is written in Markdown, so its lines join
  local news = CreateFrame("SimpleHTML")
  R:Setup(news)
  R:SetMarkdown(news, "one\ntwo")
  ok(not news._text:find("<br", 1, true), "a frame that isn't a note's joins them")
end)

T.test("a table's columns are laid out for the frame", function()
  local R, html = ns.Render, CreateFrame("SimpleHTML")
  R:Setup(html, true)
  local RULE = "WHITE8X8:1:"
  local function aligned() return html._text:find(RULE, 1, true) ~= nil end
  local doc = "| Shortcut | Does |\n| -------- | ---- |\n| Ctrl-S   | Save |\n| Ctrl-Z   | Undo |"
  html:SetWidth(400)
  R:SetMarkdown(html, doc)
  ok(aligned(), "columns line up in a frame that's wide enough")
  ok(not html._text:find("|||r", 1, true), "with no separators between the cells")
  -- the same text is laid out again for another width, and comes back for the first
  html:SetWidth(40)
  R:SetMarkdown(html, doc)
  ok(not aligned(), "a frame that's too narrow shows the cells between separators")
  html:SetWidth(400)
  R:SetMarkdown(html, doc)
  ok(aligned(), "and wide again, the columns line up again")
  -- and for another font size
  local before = html._text
  local size = ns.settings.renderFontSize
  ns.settings.renderFontSize = (size or 13) + 6
  R:UpdateFonts()
  ok(aligned() and html._text ~= before, "a new font size lays the table out again")
  ns.settings.renderFontSize = size
  R:UpdateFonts()
  eq(html._text, before, "and the old size gives the old layout")
  -- a note with a table and a list keeps its boxes and items
  R:SetMarkdown(html, "- [ ] one\n- [x] two\n\n" .. doc)
  ok(aligned() and html.mdnTasks == 2, "boxes are counted in a note with a table")
  eq(R:ToggleTask(html, 1), "- [x] one\n- [x] two\n\n" .. doc, "and can be checked")
end)

T.test("checking a task's box", function()
  if not ns.LSHM then return end
  local function lines(...) return table.concat({ ... }, "\n") end
  -- the links in what a frame shows, in order
  local function links(html)
    local out = {}
    for link in html._text:gmatch('<a href="(mdntask:%d+)">') do out[#out + 1] = link end
    return table.concat(out, " ")
  end

  -- four boxes are shown; the two in code are text
  local note = Notes:Create("To do", lines(
    "- [ ] one", "- [x] two", "", "```", "- [ ] fenced", "```", "", "    - [ ] indented", "",
    "> 1. [ ] quoted", "", "- [ ] last"), "account")
  E:LoadNote(note.id)
  MOCK.Tick()
  local preview = E.previewHTML
  eq(links(preview), "mdntask:1 mdntask:2 mdntask:3 mdntask:4", "each box shown is a link, numbered")
  eq(preview.mdnTasks, 4)

  -- in the preview, a click changes the editor's text
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:1", "")
  eq(E.editor:GetText():match("[^\n]+"), "- [x] one", "a click checks the box")
  ok(E.dirty, "which is a change to save")
  ok(preview._text:find('<a href="mdntask:1">|TInterface\\RaidFrame\\ReadyCheck-Ready', 1, true), "and the preview shows it")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:2", "")
  ok(E.editor:GetText():find("- [ ] two", 1, true), "a click on a checked box clears it")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:3", "")
  ok(E.editor:GetText():find("> 1. [x] quoted", 1, true), "the third box shown is the fifth in the text")
  ok(E.editor:GetText():find("- [ ] fenced", 1, true) and E.editor:GetText():find("    - [ ] indented", 1, true),
    "the ones in code stay as written")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:4", "")
  ok(E.editor:GetText():find("- [x] last", 1, true))
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:9", "")
  ctrl("Z")
  ok(E.editor:GetText():find("- [ ] last", 1, true), "Undo takes a click back")
  -- a preview that's behind the text is only brought up to date
  E.editor.editBox:SetFocus()
  E.editor.editBox:SetCursorPosition(0)
  MOCK.Paste(E.editor.editBox, "- [ ] new\n")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:1", "")
  ok(E.editor:GetText():find("^%- %[ %] new\n%- %[x%] one"), "a click in a preview behind the typing changes nothing")
  eq(links(preview), "mdntask:1 mdntask:2 mdntask:3 mdntask:4", "until it's shown again")
  MOCK.Tick()
  eq(preview.mdnTasks, 5)
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdntask:1", "")
  ok(not GameTooltip:IsShown() or GameTooltip._text ~= "mdntask:1", "a box has no tooltip")
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdntask:1", "")
  E:Save()

  -- pinned, a click saves the note, and the editor's text follows
  local f = V:Open(note.id)
  MOCK.FireAll("OnSizeChanged", 300, 200)
  MOCK.Tick()
  local html = f.html
  eq(html.mdnTasks, 5)
  MOCK.FireScript(html, "OnHyperlinkClick", "mdntask:1", "")
  ok(note.text:find("^%- %[x%] new\n"), "a click in the pinned note saves it")
  ok(html._text:find('<a href="mdntask:1">|TInterface\\RaidFrame\\ReadyCheck-Ready', 1, true), "and shows it")
  eq(E.editor:GetText(), note.text, "the editor has the same text")
  ok(not E.dirty, "with nothing to save")
  -- with unsaved changes in the editor, the same line changes there
  E.editor.editBox:SetCursorPosition(0)
  MOCK.Type(E.editor.editBox, "# Today\n")
  MOCK.FireScript(html, "OnHyperlinkClick", "mdntask:5", "")
  ok(note.text:find("- [x] last", 1, true) and not note.text:find("# Today", 1, true), "the saved note gets the click only")
  ok(E.editor:GetText():find("^# Today\n") and E.editor:GetText():find("- [x] last", 1, true),
    "and the editor keeps its changes, with the box checked")
  ok(E.dirty)
  E:Save()

  -- locked, clicks go through the note, except on a box
  click(f.lockButton)
  MOCK.mouseOver = nil
  MOCK.cursorPos = { 100, 100 }
  MOCK.Tick()
  eq(f:IsMouseEnabled(), false, "locked, the window lets clicks through")
  ok(html:IsMouseEnabled() and not html:IsMouseClickEnabled(), "and so does the note, which watches the mouse")
  MOCK.FireScript(html, "OnHyperlinkEnter", "note:Raid Plan", "")
  ok(not html.mdnOverTask, "another link isn't a box")
  MOCK.FireScript(html, "OnHyperlinkClick", "note:Raid Plan", "")
  ok(not V:IsOpen(Notes:FindByTitle("Raid Plan").id), "and does nothing while it's locked")
  MOCK.FireScript(html, "OnHyperlinkEnter", "mdntask:2", "")
  MOCK.Tick()
  ok(html:IsMouseClickEnabled(), "with the cursor on a box, the note takes clicks")
  eq(f:IsMouseEnabled(), false, "the window around it still doesn't")
  MOCK.FireScript(html, "OnHyperlinkClick", "mdntask:2", "")
  ok(note.text:find("- [ ] one", 1, true), "so the box can be clicked")
  MOCK.Tick()
  ok(html:IsMouseClickEnabled(), "and again, while the cursor stays on it")
  MOCK.FireScript(html, "OnHyperlinkLeave", "mdntask:2", "")
  MOCK.Tick()
  ok(not html:IsMouseClickEnabled(), "off the box, clicks go through again")
  -- a box the cursor left with the window: nothing says so, but the window knows
  MOCK.FireScript(html, "OnHyperlinkEnter", "mdntask:2", "")
  MOCK.cursorPos = nil
  MOCK.Tick()
  ok(not html:IsMouseClickEnabled(), "nor does it take clicks once the cursor has left the window")
  -- holding Alt, it's all in use, as before
  MOCK.cursorPos = { 100, 100 }
  MOCK.keys.alt = true
  MOCK.Tick()
  ok(f:IsMouseEnabled() and html:IsMouseClickEnabled(), "holding Alt, the whole window takes the mouse")
  MOCK.keys.alt = false
  MOCK.cursorPos = nil

  -- a locked note without boxes doesn't watch the mouse
  E.editor:SetText("no boxes")
  E:Save()
  MOCK.Tick()
  eq(html.mdnTasks, 0)
  eq(html:IsMouseEnabled(), false, "a locked note with no boxes lets the mouse be")

  V:Close(note.id)
  ns.charDB.viewers[note.id] = nil
  Notes:Delete(note.id)
  E:LoadNote(Notes:FindByTitle("Raid Plan").id)
end)

T.test("moving a list item in the text", function()
  if not ns.LSHM then return end
  local Move = ns.Reorder.Move
  local function lines(...) return table.concat({ ... }, "\n") end
  eq(Move("- a\n- b\n- c", 1, 3, true), "- b\n- c\n- a", "down, it goes after the item it's dropped on")
  eq(Move("- a\n- b\n- c", 3, 1, true), "- c\n- a\n- b", "up, before it")
  eq(Move("1. one\n2. two\n3. three\n\nafter", 3, 1, true), "1. three\n2. one\n3. two\n\nafter",
    "the numbers stay in order")
  eq(Move("- [ ] a\n- [x] b\n- c", 2, 1, true), "- [x] b\n- [ ] a\n- c", "a task takes its box along")
  eq(Move("- a\n  more a\n  - a1\n  - a2\n- b\n- c", 1, 5, true), "- b\n- c\n- a\n  more a\n  - a1\n  - a2",
    "an item takes its other lines and the items in it along")
  eq(Move("- a\n- b\n  - b1\n- c", 1, 3, true), "- b\n  - b1\n- a\n- c", "an item inside another stands for the one it's in")
  eq(Move("- a\n  - a1\n  - a2\n  - a3\n- b", 4, 2, true), "- a\n  - a3\n  - a1\n  - a2\n- b", "items inside an item move among themselves")
  eq(Move("- a\n\n- b\n\n- c\n\nafter", 3, 1, true), "- c\n\n- a\n\n- b\n\nafter", "blank lines between items stay between them")
  eq(Move("- a\n- b\n\n  b2\n\nafter", 2, 1, true), "- b\n\n  b2\n- a\n\nafter", "the last item's second paragraph goes with it")
  eq(Move("> - a\n> - b\n> - c\n\nx", 1, 3, true), "> - b\n> - c\n> - a\n\nx", "in a quote")
  eq(Move(lines("- a", "", "```", "- x", "- y", "```", "", "- b", "- c"), 2, 3, true),
    lines("- a", "", "```", "- x", "- y", "```", "", "- c", "- b"), "the second item shown isn't the second line that looks like one")
  eq(Move("- a\n- \n- b", 1, 2, true), "- b\n- a\n- ", "a marker with no text is part of the item before it")
  eq(Move("- a\n- b\n\n> quote\n\nafter", 1, 2, true), "- b\n- a\n\n> quote\n\nafter", "a quote after the list isn't part of its last item")
  eq(Move("> - a\n> - b\n>\n> more\n\nx", 1, 2, true), "> - b\n> - a\n>\n> more\n\nx", "nor the rest of the quote a list is in")
  -- bullets, then numbers: two lists, that look like one
  local mixed = "- a\n- [ ] b\n1. c\n2. d\n\n> quote"
  eq(Move(mixed, 1, 4, true), "- [ ] b\n- c\n1. d\n2. a\n\n> quote", "an item goes to the end of the list that follows its own")
  eq(Move(mixed, 3, 4, true), "- a\n- [ ] b\n1. d\n2. c\n\n> quote")
  eq(Move(mixed, 4, 1, true), "- d\n- a\n1. [ ] b\n2. c\n\n> quote", "and back up into the one before")
  eq(Move(mixed, 2, 3, true), "- a\n- c\n1. [ ] b\n2. d\n\n> quote", "each place keeps its marker")
  eq(select(3, Move(mixed, 1, 4, true)), 4, "it says where the item is now")
  local welcome = "## Formatting\n\n- **Bold**, and `code`\n- [ ] A task\n- [x] Install\n1. Numbered\n2. Lists\n\n> [!TIP]\n> Select some text.\n\n## More"
  for from = 1, 4 do
    local moved, count, now = Move(welcome, from, 5, true)
    ok(moved and count == 5 and now == 5, ("item %d of the welcome note's list goes to its end"):format(from))
  end
  eq(Move("- a\n- b\n\n1. c\n2. d", 1, 3, true), "- b\n- c\n\n1. a\n2. d", "with a blank line between the two as well")
  eq(Move("- a\n  - a1\n  1. a2\n- b", 2, 3, true), "- a\n  - a2\n  1. a1\n- b", "inside an item too")
  eq(Move("- a\r\n- b\r\n- c", 3, 1, true), "- c\r\n- a\r\n- b", "lines that end in CR LF keep them")
  -- A line that isn't read as the item it is doesn't stop the other lists' items moving. The
  -- move is given the lists and items the note shows, as a drag gives them.
  local function shape(s) return select(2, ns.Render.ToHTML(s, true, true)).shape end
  for _, odd in ipairs({ "- - x", "* * x", "- 1. x", "1. 2. 3. x", "- ```\n  - x\n  ```", "-  \n  text", "12345678901. x" }) do
    local note = "- a\n- b\n\npara\n\n" .. odd
    local moved, _, now, result = Move(note, 1, 2, true, shape(note))
    eq(moved, "- b\n- a\n\npara\n\n" .. odd, ("a list moves its items in a note with the line %q"):format(odd))
    eq(now, 2)
    eq(result, shape(moved), "and says what the note then shows")
  end
  eq(Move("- - x\n- b", 1, 3, true, shape("- - x\n- b")), nil, "the items of the list such a line is in stay put")
  local crossed = "- - w1z\n- ```\n  - w5z"
  eq(Move(crossed, 1, 2, true, shape(crossed)), nil, "one line too many and one too few don't make another item the one that moves")
  eq(Move("- a\n- b", 1, 2, true, shape("- a\n- b\n- c")), nil, "a text that doesn't show what the note does is left alone")
  -- moves that aren't made
  eq(Move("- a\n- b\n\n> - c\n> - d", 1, 3, true), nil, "into a list in a quote")
  eq(Move("- a\n- b", 1, 1, true), nil, "onto itself")
  eq(Move("- a\n  - a1\n- b", 1, 2, true), nil, "onto an item inside it")
  eq(Move("- a\n  - a1\n- b", 2, 3, true), nil, "out of the item it's in")
  eq(Move("- a\n- b\n\npara\n\n- c\n- d", 1, 3, true), nil, "to another list")
  eq(Move("- a\n- b", 1, 5, true), nil, "onto an item that isn't there")
  -- every line is kept, whatever is moved where
  local text = lines("# Plan", "", "1. first", "   - [ ] sub one", "   - [x] sub two", "2. second", "", "   more of it",
    "3. third", "", "> - quoted", "> - again", "", "- last list", "- its end", "after it")
  local function sorted(s)
    local out = {}
    for line in (s .. "\n"):gmatch("([^\n]*)\n") do out[#out + 1] = line:gsub("^([%s>]*)%d+%.", "%1#.") end
    table.sort(out)
    return table.concat(out, "\n")
  end
  local made = 0
  for from = 1, 9 do
    for to = 1, 9 do
      local moved = Move(text, from, to, true)
      if moved then
        made = made + 1
        eq(sorted(moved), sorted(text), ("every line is kept, moving %d to %d"):format(from, to))
        eq(select(2, ns.Render.ToHTML(moved, true, true)).items, 9, "and there are as many items")
      end
    end
  end
  ok(made >= 12, "and the moves within a list are made")
end)

T.test("dragging a list item", function()
  if not ns.LSHM then return end
  local R = ns.Render
  -- A drag in html: a press with the cursor on the link `from`, the cursor moved off it and
  -- onto each of the links after it, and the button let go. `during` runs before it is.
  local function drag(html, from, over, during)
    MOCK.mouseOver = html
    MOCK.cursorPos = { 100, 100 }
    MOCK.FireScript(html, "OnHyperlinkEnter", from, "")
    MOCK.Tick()
    MOCK.buttons = { LeftButton = true }
    MOCK.Tick()
    MOCK.cursorPos = { 100, 60 }
    MOCK.FireScript(html, "OnHyperlinkLeave", from, "")
    MOCK.Tick()
    for _, link in ipairs(over) do
      MOCK.FireScript(html, "OnHyperlinkEnter", link, "")
      MOCK.Tick()
    end
    if during then during() end
    MOCK.buttons = nil
    MOCK.Tick()
  end

  local note = Notes:Create("Shopping", "- one\n- [ ] two [x](note:Raid Plan)\n- three\n\npara\n\n1. a\n2. b", "account")
  E:LoadNote(note.id)
  MOCK.Tick()
  local preview = E.previewHTML
  local ed = E.editor
  eq(preview.mdnItems, 5)
  local GRIP = "|TInterface\\AddOns\\MarkdownNotepad\\Media\\Images\\grip.png"
  local function grips(html) return select(2, html._text:gsub("grip%.png", "")) end
  for item = 1, 5 do
    ok(preview._text:find(('<a href="mdngrip:%d">|TInterface\\Store'):format(item), 1, true), "each item has a handle, left of its marker")
  end
  eq(grips(preview), 0, "with nothing in it")
  ok(preview._text:find('<a href="mdnitem:3">', 1, true), "and its text is a link to drop on")
  -- the grip shows in the handle of the item the cursor is on
  MOCK.mouseOver, MOCK.cursorPos = preview, { 100, 100 }
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:2", "")
  ok(preview._text:find('<a href="mdngrip:2">' .. GRIP, 1, true), "the cursor on an item shows its grip")
  eq(grips(preview), 1, "and no other")
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdnitem:2", "")
  MOCK.Tick()
  ok(preview._text:find('<a href="mdngrip:2">' .. GRIP, 1, true), "it stays while the cursor is between the item's links")
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdngrip:4", "")
  ok(preview._text:find('<a href="mdngrip:4">' .. GRIP, 1, true) and grips(preview) == 1, "the cursor on a handle shows its grip too")
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdngrip:4", "")
  MOCK.mouseOver = nil
  MOCK.Tick()
  eq(grips(preview), 0, "the cursor off the note puts it away")
  ok(preview._text:find('<a href="mdnin:2:note:Raid Plan">|cff3399ffx|r</a>', 1, true), "a link in an item is still a link, in its color")

  -- what a note's text can't do to its items
  local function shown(s) return (ns.Render.ToHTML(s, true, true)) end
  local forged = shown("see [g](mdngrip:2) [i](mdnitem:2) [t](mdntask:1) [n](mdnin:2:x)\n\n- a [x](mdnitem:3)\n- [ ] b")
  ok(forged:find('<a href="#mdngrip:2">', 1, true) and forged:find('<a href="#mdnitem:2">', 1, true)
    and forged:find('<a href="#mdntask:1">', 1, true) and forged:find('<a href="#mdnin:2:x">', 1, true),
    "a link written like a handle's, an item's, or a box's goes nowhere")
  ok(forged:find('<a href="mdnin:1:#mdnitem:3">', 1, true), "in an item too")
  eq(select(2, ns.Render.ToHTML("[t](mdntask:1)\n\n- [ ] b", true, true)).tasks, 1, "and isn't counted as a box")
  local game = shown("- |cffff8000|Hitem:19019::::|h[Thunderfury]|h|r text\n- b")
  ok(game:find('|Hitem:19019::::|h[Thunderfury]|h', 1, true) and not game:find('<a href="mdnitem:1">[^<]*|Hitem'),
    "a game link written out in an item isn't inside the item's link")
  ok(game:find('<a href="mdnitem:1">[^<]*text</a>'), "and the text after it is the item's")
  ok(shown("- a\n  - n\n\n  outer again\n- b"):find('<a href="mdnitem:1">%s*outer again</a>'),
    "what comes after a list inside an item is that item's, not the last one of the list")
  ok(shown("- [link](note:Raid Plan) x\n- b"):find('<a href="mdngrip:1">.-</a><a href="mdnitem:1">', 1),
    "an item that starts with a link has its marker to hover")
  local bold = select(1, ns.Render.ToHTML("- a **b** c\n- d", true, true, 1))
  ok(not bold:match('<a href="mdnitem:1">(.-)</a>'):gsub("|r|cffffd100", ""):find("|r.", 1), "the drop color goes on after bold text in the item")

  -- in the preview, a drag changes the editor's text
  drag(preview, "mdngrip:1", { "mdnitem:1", "mdnitem:2", "mdnitem:3" }, function()
    ok(R:IsDragging(preview), "a press on a handle and a move is a drag")
    ok(preview._text:find('<a href="mdngrip:3">' .. GRIP, 1, true) and grips(preview) == 1, "the item goes where the cursor is, and its grip with it")
    ok(preview._text:find('<a href="mdnitem:3">|cffffd100', 1, true) and select(2, preview._text:gsub("|cffffd100", "")) == 1, "in the color of an item being dragged")
    eq(preview._text:match('<a href="mdnitem:3">(.-)</a>'):match("one"), "one", "the preview shows it there")
    eq(ed:GetText():match("[^\n]+"), "- one", "while the text waits for the drop")
    ok(not E.dirty)
    -- the click the release makes, on what it's over, is the drop
    MOCK.FireScript(preview, "OnHyperlinkClick", "mdnin:2:note:Raid Plan", "x")
    ok(not V:IsOpen(Notes:FindByTitle("Raid Plan").id), "a link under the cursor isn't clicked by the drop")
  end)
  ok(not R:IsDragging())
  eq(ed:GetText(), "- [ ] two [x](note:Raid Plan)\n- three\n- one\n\npara\n\n1. a\n2. b", "the item moves to where it's dropped")
  ok(E.dirty, "which is a change to save")
  ok(not preview._text:find("|cffffd100", 1, true), "and the preview shows it, with nothing marked")
  eq(preview._text:match('<a href="mdngrip:3">.-</a><a href="mdnitem:3">(.-)</a>'):match("one"), "one")
  ctrl("Z")
  eq(ed:GetText():match("[^\n]+"), "- one", "Undo takes the move back")
  MOCK.Tick(0.5)

  -- onto another item's handle, box, or link
  drag(preview, "mdngrip:2", { "mdnitem:2", "mdngrip:1" })
  eq(ed:GetText():match("[^\n]+"), "- [ ] two [x](note:Raid Plan)", "onto a handle too")
  ctrl("Z")
  MOCK.Tick(0.5)
  drag(preview, "mdngrip:3", { "mdntask:1" })
  eq(ed:GetText():match("^[^\n]+\n([^\n]+)"), "- three", "or onto a task's box")
  ok(not ed:GetText():find("[x] two", 1, true), "which the drop doesn't check")
  ctrl("Z")
  MOCK.Tick(0.5)
  drag(preview, "mdngrip:3", { "mdnin:2:note:Raid Plan" })
  eq(ed:GetText():match("^[^\n]+\n([^\n]+)"), "- three", "or onto a link in an item")
  ctrl("Z")
  MOCK.Tick(0.5)
  local before = ed:GetText()
  drag(preview, "mdntask:1", { "mdnitem:3" })
  eq(ed:GetText(), before, "a box is clicked, not dragged by")
  drag(preview, "mdnitem:1", { "mdnitem:3" })
  eq(ed:GetText(), before, "and neither is an item's text")

  -- what isn't a drag, or is one that goes nowhere
  MOCK.mouseOver, MOCK.cursorPos = preview, { 100, 100 }
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdntask:1", "")
  MOCK.Tick()
  MOCK.buttons = { LeftButton = true }
  MOCK.Tick()
  MOCK.buttons = nil
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdntask:1", "")
  MOCK.Tick()
  eq(ed:GetText(), (before:gsub("%[ %]", "[x]")), "a press and release in one place is a click: the box is checked")
  ctrl("Z")
  MOCK.Tick(0.5)
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdntask:1", "")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdnitem:1", "")
  MOCK.FireScript(preview, "OnHyperlinkClick", "mdngrip:1", "")
  eq(ed:GetText(), before, "a click on an item's marker or text does nothing")
  drag(preview, "mdngrip:1", { "mdnitem:4" })
  eq(ed:GetText(), before, "an item isn't moved to another list")
  drag(preview, "mdngrip:1", { "mdnitem:3" }, function() MOCK.mouseOver = nil end)
  eq(ed:GetText(), before, "let go off the note, it stays where it was")
  drag(preview, "mdngrip:1", { "mdnitem:3" }, function() MOCK.buttons.RightButton = true; MOCK.Tick() end)
  eq(ed:GetText(), before, "a right click calls it off")
  ok(not R:IsDragging())
  ok(preview._text:match('<a href="mdnitem:1">(.-)</a>'):find("one", 1, true) and not preview._text:find("|cffffd100", 1, true),
    "and the preview shows the item back where it was")
  -- the item that changed places with it is now under the cursor: that doesn't send it back
  drag(preview, "mdngrip:1", { "mdnitem:2" }, function()
    MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:1", "")
    MOCK.Tick()
    ok(preview._text:find('<a href="mdngrip:2">' .. GRIP, 1, true), "the item stays put until the cursor turns back")
    MOCK.cursorPos = { 100, 70 }
    MOCK.Tick()
    MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:1", "")
    MOCK.Tick()
    ok(preview._text:find('<a href="mdngrip:1">' .. GRIP, 1, true), "and then it goes back")
  end)
  eq(ed:GetText(), before, "dropped where it started, nothing changes")
  ok(not R:IsDragging())
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdnitem:1", "")
  -- the cursor on a marker with the button already down isn't a press on it
  MOCK.mouseOver, MOCK.cursorPos = preview, { 100, 100 }
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:1", "")
  MOCK.buttons = { LeftButton = true }
  MOCK.Tick()
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdngrip:1", "")
  MOCK.Tick()
  MOCK.cursorPos = { 100, 60 }
  MOCK.Tick()
  ok(not R:IsDragging(), "the button was down before the cursor came onto the handle")
  MOCK.buttons = nil
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdngrip:1", "")
  MOCK.Tick()

  -- a frame that says nothing while the button is down says where the cursor is once it's up
  drag(preview, "mdngrip:1", {})
  ok(R:IsDragging(preview), "let go on no item it knows of, the drag waits a moment")
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:2", "")
  eq(ed:GetText():match("^[^\n]+\n([^\n]+)"), "- one", "and drops on the item the frame then says the cursor is on")
  ok(not R:IsDragging())
  ctrl("Z")
  MOCK.Tick(0.5)
  drag(preview, "mdngrip:1", {})
  MOCK.Tick(0.5)
  ok(not R:IsDragging(), "if it says nothing, the drag is called off")
  MOCK.FireScript(preview, "OnHyperlinkEnter", "mdnitem:2", "")
  eq(ed:GetText(), before)
  MOCK.FireScript(preview, "OnHyperlinkLeave", "mdnitem:2", "")
  E:Save()

  -- pinned, a drag saves the note, and the editor's text follows
  local f = V:Open(note.id)
  MOCK.FireAll("OnSizeChanged", 300, 200)
  MOCK.Tick()
  local html = f.html
  local window
  f.StartMoving = function() window = true end
  drag(html, "mdngrip:3", { "mdnitem:1" }, function() MOCK.FireScript(html, "OnDragStart") end)
  ok(not window, "the window isn't moved by a drag of an item")
  eq(note.text:match("[^\n]+"), "- three", "a drag in the pinned note saves it")
  eq(ed:GetText(), note.text, "and the editor has the same text")
  ok(not E.dirty)
  MOCK.FireScript(html, "OnDragStart")
  ok(window, "a drag of anything else moves the window, as before")
  -- a press on a handle, and the window's drag starting before the item's has
  window = nil
  MOCK.mouseOver, MOCK.cursorPos = html, { 100, 100 }
  MOCK.FireScript(html, "OnHyperlinkEnter", "mdngrip:1", "")
  MOCK.Tick()
  MOCK.buttons = { LeftButton = true }
  MOCK.FireScript(html, "OnDragStart")
  ok(not window, "a press on a handle never moves the window")
  MOCK.buttons = nil
  MOCK.FireScript(html, "OnHyperlinkLeave", "mdngrip:1", "")
  MOCK.Tick()
  f.StartMoving = nil
  -- let go where the note is scrolled out of sight, or once its owner has shown another text
  local saved = note.text
  local scroll = html:GetParent()
  local mouse = scroll._mouse
  drag(html, "mdngrip:1", { "mdnitem:2" }, function() scroll._mouse = false end)
  scroll._mouse = mouse
  eq(note.text, saved, "let go off the part of the note its window shows, the item goes back")
  drag(html, "mdngrip:1", { "mdnitem:2" }, function()
    local working = R:GetText(html)
    ok(working ~= saved)
    R:SetMarkdown(html, working)
    ok(not R:IsDragging(), "a text its owner gives the note ends the drag")
    eq(R:GetText(html), working, "and is the text it shows, whatever it is")
  end)
  R:SetMarkdown(html, note.text)
  drag(html, "mdngrip:1", { "mdnitem:2" }, function()
    R:Relayout(html)
    ok(not R:IsDragging() and R:GetText(html) == saved, "laid out again, the note shows what it did before the drag")
  end)
  eq(note.text, saved)
  -- with unsaved changes in the editor, the note is left alone
  ed.editBox:SetCursorPosition(0)
  MOCK.Type(ed.editBox, "# Today\n")
  saved = note.text
  drag(html, "mdngrip:1", { "mdnitem:3" })
  eq(note.text, saved, "the editor's unsaved changes come first")
  ok(MOCK.printed[#MOCK.printed]:find("aren't saved", 1, true), "and it says so")
  E:Save()
  MOCK.Tick()
  drag(html, "mdngrip:1", { "mdnitem:3" })
  ok(note.text:find("^# Today\n%- one\n"), "saved, the item moves")

  -- locked, the items stay where they are
  click(f.lockButton)
  saved = note.text
  drag(html, "mdngrip:1", { "mdnitem:3" })
  eq(note.text, saved, "a locked note's items aren't dragged")
  eq(grips(html), 0, "and it shows no grip")
  MOCK.FireScript(html, "OnHyperlinkLeave", "mdnitem:3", "")
  click(f.lockButton)

  -- the news has lists, and nothing to drag
  ns.News:Show()
  local news = MarkdownNotepadNews.html
  ok(news._text:find("<br />", 1, true) and not news._text:find("mdngrip", 1, true) and not news._text:find("mdnitem", 1, true),
    "a frame that keeps no text has no items to drag")
  ns.News:Hide()

  MOCK.mouseOver, MOCK.cursorPos = nil, nil
  V:Close(note.id)
  ns.charDB.viewers[note.id] = nil
  Notes:Delete(note.id)
  E:LoadNote(Notes:FindByTitle("Raid Plan").id)
end)

T.test("the footer and the news", function()
  local footer = buttons(E.footer)
  local function url(label)
    click(footer[label])
    eq(MOCK.popup and MOCK.popup.which, "MARKDOWNNOTEPAD_URL", label .. " shows a link to copy")
    return MOCK.popup.editBox:GetText()
  end
  eq(url("Discord"), "https://discord.gg/eThqxM78xm")
  eq(url("Donate on Ko-fi"), "https://ko-fi.com/twintop")
  ok(url("GitHub Issues"):find("^https://github%.com/.+/issues/$"), "GitHub Issues links to the issues")

  local version
  for _, fs in ipairs(children(E.footer, "FontString")) do
    if fs:GetText() == ns.fullVersion then version = fs end
  end
  ok(version, "the footer shows the version")

  click(footer["News"])
  local news = MarkdownNotepadNews
  ok(news:IsShown(), "News opens the news")
  if ns.LSHM then ok(news.html._text:find(ns.fullVersion, 1, true), "with what's new in this version") end
  local showAgain = children(news, "Button")
  local check
  for _, b in ipairs(showAgain) do if b.text and b.text:GetText() == "Show on new version release" then check = b end end
  click(check)
  eq(ns.db.news.enabled, false, "its check box stops it opening for new versions")
  click(check)
  eq(ns.db.news.enabled, true)
  MOCK.FireScript(news.html, "OnHyperlinkClick", "#12", "#12")
  ok(MOCK.popup.editBox:GetText():find("/issues/12$"), "#12 in the news links to that issue")
  click(footer["News"])
  ok(not news:IsShown(), "News closes it again")
  SlashCmdList.MARKDOWNNOTEPAD("news")
  ok(news:IsShown(), "/mdn news opens it")
  ns.News:Hide()
end)

T.test("slash commands", function()
  local before = #MOCK.printed
  SlashCmdList.MARKDOWNNOTEPAD("list")
  ok(#MOCK.printed > before, "list prints the notes")
  SlashCmdList.MARKDOWNNOTEPAD("show raid plan")
  ok(V:IsOpen(Notes:FindByTitle("Raid Plan").id), "show pins a note")
  SlashCmdList.MARKDOWNNOTEPAD("hide")
  ok(not V:IsOpen(Notes:FindByTitle("Raid Plan").id), "hide unpins them all")
  SlashCmdList.MARKDOWNNOTEPAD("edit Mage things")
  eq(E.titleBox:GetText(), "Mage things")
  SlashCmdList.MARKDOWNNOTEPAD("show nothing by this name")
  SlashCmdList.MARKDOWNNOTEPAD("reset")
  SlashCmdList.MARKDOWNNOTEPAD("help")
  SlashCmdList.MARKDOWNNOTEPAD("new")
  eq(E.current.id, nil)
  MarkdownNotepad_OnAddonCompartmentEnter(nil, UIParent)
  MarkdownNotepad_OnAddonCompartmentLeave()
  MarkdownNotepad_OnAddonCompartmentClick()
  ok(not E.frame:IsShown(), "the compartment toggles the editor")
  MarkdownNotepad_OnAddonCompartmentClick()
end)

T.test("deleting a note", function()
  local raid = Notes:FindByTitle("Raid Plan")
  V:Open(raid.id)
  E:LoadNote(raid.id)
  click(buttons(E.header)["Delete"])
  eq(MOCK.popup.which, "MARKDOWNNOTEPAD_DELETE")
  MOCK.ClickPopup(1)
  eq(Notes:Get(raid.id), nil, "the note is gone")
  ok(not V:IsOpen(raid.id), "its window is closed")
  eq(ns.charDB.viewers[raid.id], nil, "and forgotten")
  eq(E.current.id, nil, "the editor moves to a new note")
end)

T.test("autosave", function()
  local mage = Notes:FindByTitle("Mage things")
  local before = mage.text
  E:LoadNote(mage.id)
  local eb = E.editor.editBox
  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " one")
  MOCK.Tick(2.5)
  ok(E.dirty, "off, nothing is saved by itself")

  -- turned on in the settings: the changes so far are saved a moment later
  E:ToggleSettings(E.sidebarToggle)
  for _, check in ipairs(children(E.settingsPopup, "Button")) do
    if check.text and check.text:GetText() == "Autosave" then click(check) end
  end
  E.settingsPopup:Hide()
  eq(ns.settings.autosave, true)
  eq(buttons(E.header)["Save Copy"].tipText, "Save this note as a new note, and edit that one. (Ctrl-Shift-S)",
    "Save Copy's tooltip doesn't talk of changes that aren't saved")
  eb:SetFocus()
  MOCK.Tick(1.5)
  MOCK.Type(eb, " two")
  MOCK.Tick(1.5)
  ok(E.dirty, "each change puts the save off")
  MOCK.Tick(0.6)
  ok(not E.dirty, "until there's been none for a moment")
  eq(mage.text, before .. " one two")
  ok(E.statusText:GetText():find("Saved", 1, true), "the status says so")
  ctrl("Z")
  ok(E.editor:GetText() ~= mage.text, "undo goes on past an autosave")
  ctrl("Y")
  eq(E.editor:GetText(), mage.text)

  -- the title box is left as it's typed: a space at its end is for the next word
  E.titleBox:SetFocus()
  E.titleBox:SetText("Mage things ")
  MOCK.FireScript(E.titleBox, "OnTextChanged", true)
  MOCK.Tick(2.1)
  eq(mage.title, "Mage things", "the title is saved")
  eq(E.titleBox:GetText(), "Mage things ", "as it's typed")
  ok(not E.dirty, "with nothing left to save")

  local popups = #MOCK.popups
  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " three")
  E:RequestLoad(Notes:FindByTitle("Welcome to Markdown Notepad").id)
  eq(#MOCK.popups, popups, "opening another note doesn't ask")
  eq(mage.text, before .. " one two three", "it saves the changes first")
  eq(E.titleBox:GetText(), "Welcome to Markdown Notepad", "and opens the other note")

  -- a new note is saved too, its title box left empty to type in
  E:NewNote()
  eb:SetFocus()
  MOCK.Type(eb, "new words")
  MOCK.Tick(2.1)
  local fresh = Notes:Get(E.current.id)
  ok(fresh, "a new note is saved")
  eq(fresh.title, "Untitled")
  eq(E.titleBox:GetText(), "")
  ok(not E.dirty)

  MOCK.Type(eb, " more")
  E:Hide()
  eq(fresh.text, "new words more", "closing the editor saves")
  E:Show()

  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " copied")
  click(buttons(E.header)["Save Copy"])
  eq(fresh.text, "new words more copied", "Save Copy saves the note first")
  local copy = Notes:Get(E.current.id)
  eq(copy.title, "Untitled (copy)", "then copies it")
  eq(copy.text, fresh.text)

  eb:SetFocus()
  eb:SetCursorPosition(#E.editor.display)
  MOCK.Type(eb, " at logout")
  MOCK.Fire("PLAYER_LOGOUT")
  eq(copy.text, "new words more copied at logout", "a logout saves")
  eq(ns.db.draft, nil, "with nothing to keep for the next login")
  eq(#MOCK.popups, popups, "and nothing asked")

  Notes:Delete(fresh.id)
  Notes:Delete(copy.id)
  -- the last test keeps unsaved changes
  ns.settings.autosave = false
end)

T.test("unsaved changes are kept at logout", function()
  E:NewNote()
  E.titleBox:SetText("Draft")
  local eb = E.editor.editBox
  eb:SetFocus()
  MOCK.Type(eb, "draft | text")
  local welcome = Notes:FindByTitle("Welcome to Markdown Notepad")
  V:Open(welcome.id)
  MOCK.Fire("PLAYER_LOGOUT")
  eq(ns.db.draft.text, "draft | text")
  eq(ns.db.draft.title, "Draft")
  -- as 1.0.0 left it: its welcome note wrapped at 100 characters, never changed (test_reload.lua
  -- checks it gets this version's text)
  welcome.text = "Write in **Markdown** on the left, and see it rendered on the right. *Save* keeps the note; it's\nlisted"
  welcome.modified = welcome.created
  MarkdownNotepadDB.version = 1
  SAVED_DB ="MarkdownNotepadDB = " .. MOCK.Serialize(MarkdownNotepadDB)
  SAVED_CHAR = "MarkdownNotepadCharDB = " .. MOCK.Serialize(MarkdownNotepadCharDB)
end)
