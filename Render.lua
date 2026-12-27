-- Rendering markdown into SimpleHTML frames, for the editor's preview and the pinned notes, and
-- what their links do when clicked.

local ADDON, ns = ...
local L = ns.Localization
local R = {}
ns.Render = R

-- A task's box is a link, so a click can check it. The library writes the same text for every
-- box, so the link it writes holds the box's state (0 open, 1 done), and ToHTML numbers the
-- links as they come: mdntask:1, mdntask:2, ...
-- (The link the library is given starts with OWN, a character no note's text keeps: a link
-- written in a note isn't taken for a box.)
local TASK = "mdntask"
local OWN = "\5"
local TASK_LINK = '<a href="' .. TASK .. ':%d">'
local TASK_OWN = '<a href="' .. OWN .. TASK .. ':%d">'
local TASK_PATTERN = '<a href="' .. OWN .. TASK .. ':(%d)">'

-- A list's items can be dragged to another place in the list (Reorder.lua moves them in the
-- text). SimpleHTML tells only which link the cursor is on, never where anything is, so all of
-- an item is links that name it, by its number in the order the items are shown:
--   mdngrip:3      its handle, which is what it's dragged by: a place left of its marker,
--                  where a grip shows while the cursor is on the item
--   mdnitem:3      its marker and text
--   mdnin:3:LINK   a link in its text, which is still LINK to click
-- The library marks where each list and item starts (Reorder's marks), and ToHTML makes the
-- links. A link written in a note that starts like one of these is made a link to nothing.
local GRIP, ITEM, INSIDE = "mdngrip", "mdnitem", "mdnin"
local ITEM_MARK = ns.Reorder.ITEM_MARK
local LIST_OPEN, LIST_CLOSE = "\3", "\4"
local NOT_TEXT = "[" .. ITEM_MARK .. LIST_OPEN .. LIST_CLOSE .. OWN .. "]" -- taken out of a note's text

-- The handle: half as wide as the text is high, with the grip in it or nothing. It's there for
-- every item, so the text doesn't shift when the grip shows.
local GRIP_ICON = "|T" .. ns.Widgets.IMAGES .. "grip.png:0:0.5:0:0:16:32:0:16:0:32:170:170:170|t"
local GRIP_SPACE = "|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t"

-- Links get their color here, not from the frame, or an item's text would have it too.
local LINK_COLOR = "|cff3399ff"
local TARGET_COLOR = "|cffffd100" -- the item a dragged one would go to

-- LibSimpleHTMLMarkdown's defaults, with a bullet that reads better than *, boxes to click, and
-- each list's and item's start marked
local renderer
if ns.LSHM then
  local config = ns.Reorder.MarkConfig(ns.LSHM.config)
  config.list_marker = "|TInterface\\COMMON\\Indicator-Yellow.PNG:0|t"
  config.task_open = TASK_OWN:format(0) .. (ns.LSHM.config.task_open or "[ ]") .. "</a>"
  config.task_done = TASK_OWN:format(1) .. (ns.LSHM.config.task_done or "[x]") .. "</a>"
  renderer = ns.LSHM:New(config)
end

local fonts = {
  p  = CreateFont("MarkdownNotepadHTMLFont"),
  h1 = CreateFont("MarkdownNotepadHTMLFontH1"),
  h2 = CreateFont("MarkdownNotepadHTMLFontH2"),
  h3 = CreateFont("MarkdownNotepadHTMLFontH3"),
}
local SCALE = { p = 1, h1 = 1.75, h2 = 1.4, h3 = 1.15 }
local COLORS = {
  p  = { 0.92, 0.92, 0.92 },
  h1 = { 1.00, 0.82, 0.00 },
  h2 = { 1.00, 0.82, 0.00 },
  h3 = { 0.45, 0.80, 1.00 },
}

local frames = setmetatable({}, { __mode = "k" }) -- every SimpleHTML set up here, and its text

local function FontSize()
  return ns.settings and ns.settings.renderFontSize or 13
end

-- Notes keep the line breaks typed in them, as chat does, unless the setting is off. (The news
-- is written in Markdown, whose lines join into paragraphs.)
local KEEP_BREAKS = { hard_breaks = true }
local function KeepBreaks(html)
  return html.mdnNote and not (ns.settings and ns.settings.keepLineBreaks == false)
end

-- sizes the fonts to the setting, and renders every frame again at the new size
function R:UpdateFonts()
  local size = FontSize()
  local file = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
  for tag, font in pairs(fonts) do
    font:SetFont(file, math.floor(size * SCALE[tag] + 0.5), "")
    font:SetShadowOffset(1, -1)
    font:SetShadowColor(0, 0, 0, 0.9)
    font:SetSpacing(tag == "p" and 2 or 0)
  end
  self:RenderAll()
end

-- renders every frame again, after a setting changed
function R:RenderAll()
  for html in pairs(frames) do
    self:CancelDrag(html)
    self:SetMarkdown(html, frames[html])
  end
end
R:UpdateFonts()
ns:On("LOGIN", function() R:UpdateFonts() end)

-- What the library needs to give a table in text columns that line up in frame: the frame's
-- font, width, scale, and link format (the library's :FrameSettings reads them), and a string
-- that's the same for the same ones. Nothing for a text with no table in it, whose HTML is the
-- same in any frame, or with a library that can't align tables.
local function TableSettings(frame, text)
  if not (frame and renderer and renderer.FrameSettings) then return nil, "" end
  if not (text:find("|", 1, true) and text:find("-", 1, true)) then return nil, "" end
  local settings = renderer:FrameSettings(frame)
  local font = settings.table_font or {}
  local key = {}
  for i, value in ipairs({ font[1] or "", font[2] or "", font[3] or "", settings.table_width or "",
                           settings.table_scale or "", settings.table_link_format or "" }) do
    key[i] = tostring(value)
  end
  return settings, table.concat(key, "\0")
end

-- The library's HTML for text: each task's box a link to its state, and each list's and
-- item's start marked. In frame, its tables' columns are laid out for that frame; without one,
-- the HTML is only read for its boxes and items, which are the same in any frame. The last few
-- are kept: a frame shows one text again and again as the cursor goes over its items, and a
-- drag asks for the same ones more than once.
local KEPT = 6
local kept, keptAt = {}, 0
local function LibraryHTML(text, keepBreaks, frame)
  keepBreaks = keepBreaks and true or false
  local settings, tables = TableSettings(frame, text)
  for _, entry in ipairs(kept) do
    if entry.text == text and entry.breaks == keepBreaks and (not frame or entry.tables == tables) then
      return entry.html
    end
  end
  local options = keepBreaks and KEEP_BREAKS or nil
  if settings then
    settings.hard_breaks = keepBreaks or nil
    options = settings
  end
  local html = renderer:ToHTML(text:gsub(NOT_TEXT, ""), options)
  keptAt = keptAt % KEPT + 1
  kept[keptAt] = { text = text, breaks = keepBreaks, tables = tables, html = html }
  return html
end

-- where the tag or comment that starts at `at` ends
local function TagEnd(s, at)
  if s:sub(at, at + 3) == "<!--" then
    local _, stop = s:find("-->", at + 4, true)
    return stop or #s
  end
  local i = at + 1
  while true do
    local c = s:find("[>\"']", i)
    if not c then return #s end
    local char = s:sub(c, c)
    if char == ">" then return c end
    local quote = s:find(char, c + 1, true)
    if not quote then return #s end
    i = quote + 1
  end
end

-- whether there's anything to see in a run of text but icons and space
local function Visible(run)
  return run:gsub("|T[^|]*|t", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):find("%S") ~= nil
end

local BLOCKS = { p = true, h1 = true, h2 = true, h3 = true, img = true, hr = true, body = true, html = true }

-- The library's HTML made into what's shown: the task boxes numbered, the links colored, and
-- the item marks taken out. With `moves`, the items are made into links (see GRIP above), with
-- the grip of item `grip` showing and the text of item `target` in the color of a place to
-- drop. An item's links go on to the end of its block, which is as far as its first lines:
-- what's below a code block in it isn't. What comes after a list inside an item is the item's
-- again.
local function Decorate(raw, moves, target, grip)
  local out, n = {}, 0
  local info = { tasks = 0, items = 0, taskItem = {} }
  local item, link -- the item, and the kind of link, that the text being read is in
  local marker -- whether what's read next is the item's marker, which may be no more than an icon
  local owners, depth = {}, 0 -- the item each open list is in, or false
  local function put(s) n = n + 1; out[n] = s end

  -- a piece of an item's text, as a link to the item
  local function putItemText(piece)
    -- (a hyperlink's start or end that's left in it would be the link's own)
    local seen = marker or Visible(piece)
    marker = nil
    if not seen or piece:gsub("||", ""):find("|[Hh]") then return put(piece) end
    put(('<a href="%s:%d">'):format(ITEM, item))
    -- in the drop color, which goes on after a color in the text ends
    put(item == target and (TARGET_COLOR .. piece:gsub("|r", "|r" .. TARGET_COLOR) .. "|r") or piece)
    put("</a>")
  end

  local pos = 1
  while true do
    local at = raw:find("[<" .. ITEM_MARK .. LIST_OPEN .. LIST_CLOSE .. "]", pos)
    local run = raw:sub(pos, (at or #raw + 1) - 1)
    if run ~= "" then
      if moves and item and not link then
        -- a game link written out in the text stays a link of its own, outside the item's
        local from = 1
        while true do
          local start, stop = run:find("|H.-|h.-|h", from)
          if start ~= from then putItemText(run:sub(from, (start or #run + 1) - 1)) end
          if not start then break end
          put(run:sub(start, stop))
          from = stop + 1
          if from > #run then break end
        end
      else
        put(run)
      end
    end
    if not at then break end

    local mark = raw:sub(at, at)
    if mark == LIST_OPEN then
      depth = depth + 1
      owners[depth] = item or false
      pos = at + 1
    elseif mark == LIST_CLOSE then
      item = owners[depth] or nil
      depth = math.max(depth - 1, 0)
      pos = at + 1
    elseif mark == ITEM_MARK then
      info.items = info.items + 1
      item, marker = info.items, true
      if moves then put(('<a href="%s:%d">%s</a>'):format(GRIP, item, item == grip and GRIP_ICON or GRIP_SPACE)) end
      pos = at + 1
    else
      local stop = TagEnd(raw, at)
      local tag = raw:sub(at, stop)
      pos = stop + 1
      local closing, name = tag:match("^<(/?)(%a%w*)")
      name = name and name:lower()
      if name == "a" and closing == "/" then
        put(link == "colored" and "|r</a>" or tag)
        link = nil
      elseif name == "a" then
        local href = tag:match('href="([^"]*)"')
        if not href then
          put(tag)
          link = "other"
        elseif href:find("^" .. OWN .. TASK .. ":%d$") then
          info.tasks = info.tasks + 1
          info.taskItem[info.tasks] = item
          put(TASK_LINK:format(info.tasks))
          link = "task"
        else
          -- a note's own link that reads as a box's or an item's goes nowhere
          if href:find("^" .. TASK .. ":") or href:find("^" .. GRIP .. ":") or href:find("^" .. ITEM .. ":")
            or href:find("^" .. INSIDE .. ":") then
            href = "#" .. href
          end
          if moves and item then href = INSIDE .. ":" .. item .. ":" .. href end
          put('<a href="' .. href .. '">' .. LINK_COLOR)
          link = "colored"
        end
      else
        if BLOCKS[name] then item = nil end
        put(tag)
      end
    end
  end
  return table.concat(out), info
end

-- The HTML for text, and what's in it (how many task boxes and list items, and the item each
-- box is in): the library's, or the text as plain paragraphs without it. keepBreaks shows
-- every line break in the text; moves, target, and grip are Decorate's. frame is the SimpleHTML
-- the HTML is shown in, which its tables are laid out for.
function R.ToHTML(text, keepBreaks, moves, target, grip, frame)
  if renderer then
    local raw = LibraryHTML(text, keepBreaks, frame)
    local html, info = Decorate(raw, moves, target, grip)
    info.shape = ns.Reorder.Shape(raw)
    return html, info
  end
  local escaped = text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("|", "||"):gsub("\n", "<br/>")
  return "<html><body><p>" .. escaped .. "</p></body></html>", { tasks = 0, items = 0, taskItem = {} }
end

-- gets a SimpleHTML frame ready to show markdown; note for a frame showing notes
function R:Setup(html, note)
  html.mdnNote = note and true or nil
  for tag, font in pairs(fonts) do
    html:SetFontObject(tag, font)
    html:SetTextColor(tag, unpack(COLORS[tag]))
  end
  html:SetHyperlinkFormat("|H%s|h%s|h") -- ToHTML colors the links
  if html.SetHyperlinksEnabled then html:SetHyperlinksEnabled(true) end
  html:SetScript("OnHyperlinkClick", R.OnHyperlinkClick)
  html:SetScript("OnHyperlinkEnter", R.OnHyperlinkEnter)
  html:SetScript("OnHyperlinkLeave", R.OnHyperlinkLeave)
end

-- Shows text in html, and sizes html's height to it (its width is the caller's). An unchanged
-- text at an unchanged width and settings isn't laid out again.
function R:SetMarkdown(html, text)
  text = text or ""
  if self:IsDragging(html) and not self.showingDrag then self.DragInterrupted() end
  frames[html] = text
  local width, size, breaks = html:GetWidth(), FontSize(), KeepBreaks(html)
  -- in another text the items aren't the same ones: the cursor isn't on a handle, and no grip
  -- shows, until the frame says again which item it's on
  if html.mdnText ~= text and not self.showingDrag then html.mdnOverHandle, html.mdnGrip = nil, nil end
  local moves, target, grip = html.mdnOnMove ~= nil, html.mdnTarget, html.mdnGrip
  local _, tables = TableSettings(html, text) -- a table is laid out again if the frame's scale changes too
  if html.mdnText == text and html.mdnWidth == width and html.mdnSize == size and html.mdnBreaks == breaks
    and html.mdnTables == tables and html.mdnMoves == moves and html.mdnShownTarget == target and html.mdnShownGrip == grip then
    return
  end
  html.mdnText, html.mdnWidth, html.mdnSize, html.mdnBreaks = text, width, size, breaks
  html.mdnMoves, html.mdnShownTarget, html.mdnShownGrip, html.mdnTables = moves, target, grip, tables
  local source, info = R.ToHTML(text, breaks, moves, target, grip, html)
  html.mdnTasks, html.mdnItems, html.mdnTaskItem, html.mdnShape = info.tasks, info.items, info.taskItem, info.shape
  html:SetText(source)
  html:SetHeight(math.max(html:GetContentHeight() or 0, 1))
end

-- lays html out again at its current width
function R:Relayout(html)
  self:CancelDrag(html)
  html.mdnWidth = nil
  self:SetMarkdown(html, frames[html] or "")
end

------------------------------------------------------------------------------------------------
-- Task boxes
------------------------------------------------------------------------------------------------

-- A frame whose boxes can be clicked has html.mdnOnTask(n), called with the number of the box
-- that was: the frame's owner changes its text with R:ToggleTask and keeps it.

-- the state of each box text shows, in order, as a string of 0s and 1s
local function BoxStates(text, keepBreaks)
  local states = {}
  for state in LibraryHTML(text, keepBreaks):gmatch(TASK_PATTERN) do states[#states + 1] = state end
  return table.concat(states)
end

-- Where the character in each box is in text: on every line that could be a task, which has a
-- box after its list marker (the list may be in a quote). Not all of them are tasks: one in a
-- code block is shown as it's written.
local function BoxPositions(text)
  local found, start = {}, 1
  while start <= #text do
    local stop = text:find("\n", start, true) or #text + 1
    local at = text:sub(start, stop - 1):match("^[%s>]*%S+%s+%[()[ xX]%]%s")
    if at then found[#found + 1] = start + at - 1 end
    start = stop + 1
  end
  return found
end

local MAX_TRIES = 20

-- Text with the nth box it shows checked, or cleared if it was checked, and where in text that
-- box's character is; nil if the box isn't found. Only the library knows which lines are tasks,
-- so it's asked: a line's box is changed and the text rendered, and that line is the one if the
-- nth box shown changed and no other did. It's the nth line with a box unless one before it
-- isn't a task, so the search starts there and goes on down the text.
local function ToggleTask(text, n, keepBreaks)
  if not renderer then return end
  local states = BoxStates(text, keepBreaks)
  local state = states:sub(n, n)
  if state == "" then return end
  local want = states:sub(1, n - 1) .. (state == "0" and "1" or "0") .. states:sub(n + 1)
  local found, tries = BoxPositions(text), 0
  local function try(k)
    local at = found[k]
    tries = tries + 1
    local changed = text:sub(1, at - 1) .. (text:sub(at, at) == " " and "x" or " ") .. text:sub(at + 1)
    if BoxStates(changed, keepBreaks) == want then return changed, at end
  end
  for k = n, #found do
    if tries >= MAX_TRIES then return end
    local changed, at = try(k)
    if changed then return changed, at end
  end
  for k = math.min(n - 1, #found), 1, -1 do
    if tries >= MAX_TRIES then return end
    local changed, at = try(k)
    if changed then return changed, at end
  end
end

-- the text html shows
function R:GetText(html)
  return frames[html] or ""
end

-- html's text with the nth box it shows changed (nil if it can't be), the text it shows now,
-- and where in the text the box's character is
function R:ToggleTask(html, n)
  local text = frames[html] or ""
  local changed, at = ToggleTask(text, n, KeepBreaks(html))
  return changed, text, at
end

------------------------------------------------------------------------------------------------
-- Dragging list items
------------------------------------------------------------------------------------------------

-- A frame whose items can be dragged has html.mdnOnMove(text, shown), called when one was: text
-- is what the frame showed (shown) with the item where it was dropped. The frame's owner keeps
-- the text, and returns true if it did. It may have html.mdnCanMove() too, asked as a drag
-- starts: false, and there's no drag.
--
-- An item's grip shows while the cursor is on the item, in the handle left of its marker (the
-- frame is shown again each time it moves to another item's). A drag starts with a press on
-- the handle. As the cursor comes onto another item of the list, the frame shows the item
-- that's dragged in that one's place, so where it will be is where it is; it's kept there
-- when the button is let go. A right click, or letting go off the frame, puts it back.
--
-- The frame says which item the cursor is on when it comes onto one of its links, and where
-- nothing is: so an item moves past another as the cursor comes onto it, not half way across.
-- Then the other one may be under the cursor again, on the other side, and would move the
-- item straight back; so the item only turns back once the cursor has.
--
-- If the frame says nothing while the button is down, it does once it's up, so a drag that
-- has heard of no item waits a moment for one, and moves the item there. A press and release
-- in one place is a click, not a drag.

local DRAG_DISTANCE = 8 -- how far the cursor goes, at the interface's scale, before a press is a drag
local TURN_DISTANCE = 6 -- and how far back, before the item it's dragging turns back
local DROP_WAIT = 0.25  -- how long a drag that has heard of no item waits for one, in seconds

-- html, original (its text) and text (with the item where it is now), item (its number, in
-- text), x and y (the press), moved, heard, released, and direction and reach (which way the
-- item last went, and how far the cursor has gone that way since)
local drag
local label -- says a drag is on, beside the cursor
local watcher = CreateFrame("Frame")
watcher:Hide()

function R:IsDragging(html)
  return drag ~= nil and (html == nil or drag.html == html)
end

-- where the cursor is, at the interface's scale
local function Cursor()
  local x, y = GetCursorPosition()
  local scale = UIParent:GetEffectiveScale()
  return x / scale, y / scale
end

-- Whether the cursor is on html where it shows: a note longer than its window is on in a scroll
-- frame, which shows a part of it.
local function Over(html)
  if not (html:IsVisible() and html:IsMouseOver()) then return false end
  local parent = html:GetParent()
  while parent do
    if parent.GetObjectType and parent:GetObjectType() == "ScrollFrame" and not parent:IsMouseOver() then return false end
    parent = parent.GetParent and parent:GetParent()
  end
  return true
end

local function ShowLabel()
  if not label then
    label = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
    ns.Widgets.Backdrop(label, { 0, 0, 0, 0.85 }, { 1, 1, 1, 0.25 })
    label:SetFrameStrata("TOOLTIP")
    label:EnableMouse(false)
    local text = label:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("CENTER")
    text:SetText(L["MoveItemLabel"])
    label:SetSize(math.ceil(text:GetStringWidth()) + 16, 20)
  end
  label:Show()
end

-- shows the drag's text, with the item that's dragged in the drop color and its grip showing
local function ShowDrag()
  local html = drag.html
  html.mdnTarget, html.mdnGrip = drag.item, drag.item
  R.showingDrag = true -- SetMarkdown isn't being given a text of the owner's
  R:SetMarkdown(html, drag.text)
  R.showingDrag = nil
end

-- ends the drag, without showing anything: returns its frame, text, and original text
local function EndDrag()
  local html, text, original = drag.html, drag.text, drag.original
  drag = nil
  if label then label:Hide() end
  html.mdnTarget, html.mdnGrip, html.mdnOverHandle = nil, nil, nil
  return html, text, original
end

local function CancelDrag()
  local html, _, original = EndDrag()
  R:SetMarkdown(html, original)
end

local function Drop()
  local html, text, original = EndDrag()
  local kept = text ~= original and html.mdnOnMove and html.mdnOnMove(text, original)
  if not kept then R:SetMarkdown(html, original) end
end

-- SetMarkdown is giving the drag's frame a text of its owner's: the drag is over
function R.DragInterrupted()
  EndDrag()
end

-- calls off a drag in html, which shows what it did before
function R:CancelDrag(html)
  if drag and drag.html == html then CancelDrag() end
end

local function DragMoved()
  if not drag.moved then
    local x, y = Cursor()
    if math.abs(x - drag.x) + math.abs(y - drag.y) >= DRAG_DISTANCE then
      drag.moved = true
      ShowLabel()
      ShowDrag()
    end
  end
  return drag.moved
end

-- how far the cursor has gone the way the item last went: down the screen is a smaller y
local function Reach(y)
  if drag.direction == "down" then return math.min(drag.reach, y) end
  return math.max(drag.reach, y)
end

-- the cursor came onto a link of `item` in html
local function DragEntered(html, item)
  if not (drag and drag.html == html and item) then return end
  drag.heard = true
  if item ~= drag.item and DragMoved() then
    local _, y = Cursor()
    local direction = item > drag.item and "down" or "up"
    local turned = true
    if drag.direction and direction ~= drag.direction then
      drag.reach = Reach(y)
      turned = math.abs(y - drag.reach) >= TURN_DISTANCE
    end
    if turned then
      -- the item, in the place of the one the cursor is on; shown as notes are, it has as
      -- many items too
      local breaks = KeepBreaks(html)
      local text, _, now, shape = ns.Reorder.Move(drag.text, drag.item, item, breaks, html.mdnShape)
      if text and select(2, R.ToHTML(text, breaks, true)).shape == shape then
        drag.text, drag.item, drag.direction, drag.reach = text, now, direction, y
        ShowDrag()
      end
    end
  end
  if drag.released then Drop() end
end

local function UpdateDrag(down)
  local html = drag.html
  if not html:IsVisible() or html.mdnTasksOnly or IsMouseButtonDown("RightButton") then return CancelDrag() end
  if drag.released then
    if GetTime() - drag.released > DROP_WAIT then CancelDrag() end
    return
  end
  local x, y = Cursor()
  DragMoved()
  if drag.direction then drag.reach = Reach(y) end
  if label and label:IsShown() then
    label:ClearAllPoints()
    label:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x + 16, y - 28)
  end
  if down then return end
  if not drag.moved or not Over(html) then return CancelDrag() end
  if drag.heard then return Drop() end
  drag.released = GetTime()
end

-- puts html's grip away
local function HideGrip(html)
  html.mdnOverHandle, html.mdnGrip = nil, nil
  R:SetMarkdown(html, frames[html] or "")
end

-- Watches the frame a grip shows in: for the cursor leaving it, which puts the grip away (the
-- frame doesn't say when the cursor leaves an item for no other), and for a press while the
-- cursor is on a handle, which starts a drag. (A press that was already down when the cursor
-- came onto the handle is something else: a drag of the window, or of another item.)
watcher:SetScript("OnUpdate", function(self)
  local down = IsMouseButtonDown("LeftButton")
  if drag then
    UpdateDrag(down)
  else
    local html = self.html
    if not (html and Over(html)) or html.mdnTasksOnly then
      if html then HideGrip(html) end
      self.html = nil
      self:Hide()
    elseif down and not self.wasDown and html.mdnOverHandle and (not html.mdnCanMove or html.mdnCanMove()) then
      local x, y = Cursor()
      local text = frames[html] or ""
      drag = { html = html, original = text, text = text, item = html.mdnOverHandle, x = x, y = y }
    end
  end
  self.wasDown = down
end)

-- The cursor is on `item` in html: its grip shows, and no other. (Not during a drag, when the
-- grip stays with the item being dragged; nor in a frame whose items can't be.)
local function ShowGrip(html, item)
  if drag or not html.mdnOnMove or html.mdnTasksOnly then return end
  if watcher.html and watcher.html ~= html then HideGrip(watcher.html) end
  if watcher.html ~= html or not watcher:IsShown() then
    watcher.html = html
    watcher.wasDown = IsMouseButtonDown("LeftButton")
    watcher:Show()
  end
  if html.mdnGrip ~= item then
    html.mdnGrip = item
    R:SetMarkdown(html, frames[html] or "")
  end
end

------------------------------------------------------------------------------------------------
-- Links
------------------------------------------------------------------------------------------------

StaticPopupDialogs.MARKDOWNNOTEPAD_URL = {
  text = L["LinkCopyPopup"],
  button1 = L["OK"],
  hasEditBox = true,
  editBoxWidth = 320,
  wide = true,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  OnShow = function(self, data)
    local editBox = (self.GetEditBox and self:GetEditBox()) or self.editBox or self.EditBox
    editBox:SetText(data.url)
    editBox:HighlightText()
    editBox:SetFocus()
  end,
  EditBoxOnEnterPressed = function(self) self:GetParent():Hide() end,
  EditBoxOnEscapePressed = function(self) self:GetParent():Hide() end,
}

-- shows a popup with a url selected, ready to copy; title is what it's a link to
function ns:ShowUrl(title, url)
  StaticPopup_Show("MARKDOWNNOTEPAD_URL", title, nil, { url = url })
end

-- the full game link for a spell:, item:, currency:, or achievement: link, for chat
local function GameLink(kind, id)
  id = tonumber(id)
  if not id then return end
  local ok, link = pcall(function()
    if kind == "spell" then
      return (C_Spell and C_Spell.GetSpellLink and C_Spell.GetSpellLink(id)) or (GetSpellLink and GetSpellLink(id))
    elseif kind == "item" then
      return select(2, (C_Item and C_Item.GetItemInfo or GetItemInfo)(id))
    elseif kind == "currency" then
      return C_CurrencyInfo and C_CurrencyInfo.GetCurrencyLink and C_CurrencyInfo.GetCurrencyLink(id, 0)
    elseif kind == "achievement" then
      return GetAchievementLink and GetAchievementLink(id)
    end
  end)
  return ok and link or nil
end

local function InsertIntoChat(link)
  if ChatFrameUtil and ChatFrameUtil.InsertLink then return ChatFrameUtil.InsertLink(link) end
  if ChatEdit_InsertLink then return ChatEdit_InsertLink(link) end
end

-- A link as the library wrote it, its kind and the rest of it, and the list item it's in or
-- of, if any.
local function ReadLink(html, link)
  local item, inside = link:match("^" .. INSIDE .. ":(%d+):(.*)$")
  if item then link = inside end
  local kind, rest = link:match("^(%a+):(.*)$")
  if kind == GRIP or kind == ITEM then
    item = rest
  elseif kind == TASK then
    item = html.mdnTaskItem and html.mdnTaskItem[tonumber(rest)]
  end
  return link, kind, rest, tonumber(item)
end

function R.OnHyperlinkClick(html, link, text)
  local kind, rest
  link, kind, rest = ReadLink(html, link)
  if drag and drag.html == html and drag.moved then
    -- the end of a drag, on this link: it's dropped here, not clicked
  elseif kind == GRIP or kind == ITEM then
    -- an item's handle and text are links only so a drag can tell where it is
  elseif kind == TASK then
    local n = tonumber(rest)
    if n and html.mdnOnTask then html.mdnOnTask(n) end
  elseif html.mdnTasksOnly then
    -- a locked pinned note: only its boxes are used
  elseif kind == "note" then
    local note = ns.Notes:FindByTitle(rest)
    if note then
      ns.Viewer:Open(note.id)
    else
      ns.Print(L["NoNoteTitled"], ns.Markup.Escape(rest))
    end
  elseif link:match("^https?://") or link:match("^www%.") or kind == "mailto" then
    ns:ShowUrl(text, link)
  elseif kind and ns.LSHM and ns.LSHM.game_link_types[kind] then
    -- shift-click puts the game's own link into chat, as anywhere else
    if IsModifiedClick("CHATLINK") then
      local full = GameLink(kind, rest:match("^%d+"))
      if full then InsertIntoChat(full) end
    end
  elseif link:match("^#") then
    -- SimpleHTML can't scroll to a heading, so a [link](#heading) does nothing
  end
end

-- html.mdnOverTask is set while the cursor is on a task's box: a locked pinned note takes clicks
-- only then. Its other links show no tooltip, since they can't be clicked. html.mdnOverHandle
-- is the item whose handle the cursor is on, which a press starts a drag of.
function R.OnHyperlinkEnter(html, link)
  local kind, rest, item
  link, kind, rest, item = ReadLink(html, link)
  html.mdnOverHandle = kind == GRIP and item or nil
  if kind == TASK then html.mdnOverTask = true end
  DragEntered(html, item)
  if item then ShowGrip(html, item) end
  if kind == TASK or kind == GRIP or kind == ITEM or html.mdnTasksOnly or R:IsDragging(html) then return end
  if ns.LSHM and ns.LSHM:ShowLinkTooltip(html, link) then return end
  if kind == "note" then
    GameTooltip:SetOwner(html, "ANCHOR_CURSOR")
    local note = ns.Notes:FindByTitle(rest)
    GameTooltip:SetText(note and note.title or rest, 1, 1, 1)
    GameTooltip:AddLine(note and L["NoteLinkTooltip"] or L["NoteLinkMissing"], 0.8, 0.8, 0.8, true)
    GameTooltip:Show()
  elseif kind or link:match("^www%.") then
    GameTooltip:SetOwner(html, "ANCHOR_CURSOR")
    GameTooltip:SetText(link, 0.6, 0.8, 1, 1, true)
    GameTooltip:Show()
  end
end

function R.OnHyperlinkLeave(html)
  if html then html.mdnOverTask, html.mdnOverHandle = nil, nil end
  GameTooltip:Hide()
end
