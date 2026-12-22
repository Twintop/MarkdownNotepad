-- Moving a list item to another place in its list, in a note's text: what a drag of an item in
-- the rendered note does to the Markdown.
--
-- A drag names two of the items the note shows, by their number in the order they're shown.
-- Only LibSimpleHTMLMarkdown knows which lines of the text those are (a "- x" in a code block
-- isn't an item), so it's asked, by rendering copies of the text made for the question, never
-- shown:
--   1. Every line that could start an item gets a tag after its marker, and the library marks
--      where each list and each item starts. The tag an item shows is the line it's written on.
--   2. The item's lines are moved in the text, and in the tagged copy; the tagged copy is
--      rendered again. The move is used only if what the library shows is what it showed
--      before with that item, and all that's in it, at its new place, and nothing else changed.
-- So a text the move would change in any other way (a paragraph that would join another item,
-- a list that would split) is left as it is.
--
-- A line a tag would change the meaning of gets none ("- - x" is two items, "- ```" starts a
-- code block), and neither does an item this file doesn't read as one. Those items show no
-- tag: they, and the others of their list, stay where they are. The caller gives the lists and
-- items the note shows (Reorder.Shape), and a text whose tagged copy doesn't show the same is
-- left alone too.

local _, ns = ...
local Reorder = {}
ns.Reorder = Reorder

local LI, LIST_OPEN, LIST_CLOSE = "\2", "\3", "\4" -- an item, and a list's start and end
local MARKS = "[" .. LI .. LIST_OPEN .. LIST_CLOSE .. "]"
Reorder.ITEM_MARK = LI
Reorder.MARKS = MARKS

-- what a renderer's config needs for its lists and items to be marked
function Reorder.MarkConfig(config)
  return {
    li = LI,
    ul = (config.ul or "") .. LIST_OPEN,
    ol = (config.ol or "") .. LIST_OPEN,
    ["/ul"] = LIST_CLOSE .. (config["/ul"] or ""),
    ["/ol"] = LIST_CLOSE .. (config["/ol"] or ""),
  }
end

-- the lists and items in HTML a renderer with those marks made: its marks, in order
function Reorder.Shape(html)
  return (html:gsub("[^" .. LI .. LIST_OPEN .. LIST_CLOSE .. "]+", ""))
end

local lib = ns.LSHM
local config = lib and lib.config or {}
local prober = lib and lib:New(Reorder.MarkConfig(config))
local KEEP_BREAKS = { hard_breaks = true }

local function plain(s) return (s:gsub("%p", "%%%0")) end
local function unspaced(s) return (s:gsub("%s+", "")) end

------------------------------------------------------------------------------------------------
-- The text's lines
------------------------------------------------------------------------------------------------

local function Lines(text)
  local lines = {}
  for line in (text .. "\n"):gmatch("([^\n]*)\n") do lines[#lines + 1] = line end
  return lines
end

local function Blank(line) return line:find("^[%s>]*$") ~= nil end

-- how far in a line is indented, with the marks of a quote it's in
local function Lead(line) return #line:match("^[%s>]*") end

-- how many quotes a line is in
local function Depth(line) return select(2, line:match("^[%s>]*"):gsub(">", "")) end

-- How far in a line is indented, inside the first `depth` quotes it's in: nil if it's in
-- fewer. A quote's own mark, past those, isn't indentation: it's what the line starts with.
local function Indent(line, depth)
  local at = 1
  for _ = 1, depth do
    local _, stop = line:find("^%s*>", at)
    if not stop then return end
    at = stop + 1
  end
  return at - 1 + #line:match("^%s*", at)
end

local function Ruler(line)
  local marks = unspaced(line:gsub("^[%s>]*", ""))
  return #marks >= 3 and (marks:find("^%-+$") or marks:find("^%*+$") or marks:find("^_+$")) ~= nil
end

-- A line that could start an item: what's before its marker, the marker, and the rest (the
-- space after the marker, and the item's text, which there must be: "- " alone isn't an item).
local function SplitItem(line)
  if Ruler(line) then return end
  local before, marker, gap, rest = line:match("^([%s>]*)([%-%*%+])(%s+)(%S.*)$")
  if not before then
    before, marker, gap, rest = line:match("^([%s>]*)(%w+[%.%)])(%s+)(%S.*)$")
    if not before or #marker > 10 then return end
  end
  return before, marker, gap, rest
end

-- a line that starts something that isn't part of the item before it
local function StartsBlock(line)
  local rest = line:gsub("^[%s>]*", "")
  return rest:find("^#") ~= nil or rest:find("^```") ~= nil or rest:find("^~~~") ~= nil
    or rest:find("^|") ~= nil or Ruler(line)
end

-- The last line of the item that starts at `start`, the last of its list, looking no further
-- than `limit`: it goes on through the lines right after it, and after a blank line with lines
-- indented further than its marker.
local function ItemEnd(lines, start, limit)
  local lead, depth = Lead(lines[start]), Depth(lines[start])
  local last, i = start, start + 1
  while i <= limit do
    local line = lines[i]
    if Blank(line) then
      local j = i
      while j <= limit and Blank(lines[j]) do j = j + 1 end
      if j > limit or (Indent(lines[j], depth) or 0) <= lead then break end
      i = j
    elseif (Indent(line, depth) or 0) <= lead and (StartsBlock(line) or Depth(line) ~= depth) then
      break
    else
      last, i = i, i + 1
    end
  end
  return last
end

------------------------------------------------------------------------------------------------
-- What the library shows
------------------------------------------------------------------------------------------------

-- What's between the marks, without the space the library puts around items, which changes
-- with an item's place in its list and not with what the item is.
local function Spacing()
  local c = prober.config
  return { plain(unspaced(c.list_indent or "")), plain(unspaced(c.ensp or "")), plain(unspaced(c.emsp or "")) }
end

local function Normal(piece, spacing)
  piece = unspaced(piece)
  for _, pattern in ipairs(spacing) do
    if pattern ~= "" then piece = piece:gsub(pattern, "") end
  end
  return piece
end

-- The rendered text as its marks, in order, each with what follows it; and its lists and items.
-- An item's own piece is kept without its marker (a number stays where it is in the list when
-- the item moves), and names the line it's written on, by the tag it starts with: an item
-- with no tag has no line. Nil if the marks don't nest.
local function Parse(html, tag)
  local spacing = Spacing()
  local ensp = prober.config.ensp or ""
  local first = html:find(MARKS)
  local entries = { { mark = "", piece = Normal(html:sub(1, (first or #html + 1) - 1), spacing) } }
  local items, lists, stack = {}, {}, {}
  for mark, piece in html:gmatch("(" .. MARKS .. ")([^" .. LI .. LIST_OPEN .. LIST_CLOSE .. "]*)") do
    local entry = { mark = mark }
    entries[#entries + 1] = entry
    local list = stack[#stack]
    if mark == LIST_OPEN then
      stack[#stack + 1] = { items = {}, owner = list and list.items[#list.items], open = #entries }
      lists[#lists + 1] = stack[#stack]
    elseif mark == LIST_CLOSE then
      if not list then return end
      list.close = #entries
      stack[#stack] = nil
    else
      if not list then return end
      local _, stop = piece:find(ensp, 1, true)
      if stop then piece = piece:sub(stop + 1) end
      local line = stop and tonumber(piece:match("^" .. tag .. "(%d+)Q")) or nil
      local item = { entry = #entries, list = list, line = line }
      list.items[#list.items + 1] = item
      items[#items + 1] = item
    end
    entry.piece = Normal(piece, spacing)
  end
  if #stack > 0 then return end
  return entries, items, lists
end

local function Render(lines, keepBreaks)
  local text = table.concat(lines, "\n"):gsub(MARKS, "")
  return prober:ToHTML(text, keepBreaks and KEEP_BREAKS or nil)
end

------------------------------------------------------------------------------------------------
-- The move
------------------------------------------------------------------------------------------------

-- Text with the item shown `from`th moved to where the one shown `to`th is, among the items of
-- its own list: after it when that's further down, before it when it's further up. An item
-- inside one of those stands for the one it's in. A list that starts where another ends, with
-- no more than blank lines between them (bullets, then numbers), is one list here, as it is to
-- the eye: an item goes from one to the other, and takes the marker of the place it goes to.
-- Also returns how many items the text shows, which of them the moved one now is, and the
-- shape of what the changed text should show. Nil if the move can't be made: the two aren't in
-- one list, the text doesn't show the lists and items of `shape` (if that's given), or the
-- library doesn't show the changed text as the same items in their new order.
-- The text the last move made, with its tagged copy and what the library showed for it: a
-- drag moves an item on from where the move before put it, and needn't ask again.
local last

local function Move(text, from, to, keepBreaks, shape)
  if not prober or from == to then return end
  local lines = Lines(text)
  keepBreaks = keepBreaks and true or false

  -- A copy with a tag after the marker of every line that could start an item. A tag names
  -- the line it was first put on: `where` is the line it's on now.
  local tag, tagged, probe, where
  if last and last.text == text and last.breaks == keepBreaks then
    tag, tagged, probe, where = last.tag, last.tagged, last.probe, {}
    for i, line in ipairs(tagged) do
      local name = tonumber(line:match(tag .. "(%d+)Q"))
      if name then where[name] = i end
    end
  else
    tag, tagged = "MDNQ", {}
    while text:find(tag, 1, true) do tag = tag .. "Z" end
    for i, line in ipairs(lines) do
      local before, marker, gap, rest = SplitItem(line)
      local tags = rest ~= nil and not (SplitItem(rest) or rest:find("^```") or rest:find("^~~~"))
      tagged[i] = tags and (before .. marker .. gap .. tag .. i .. "Q " .. rest) or line
    end
    probe = Render(tagged, keepBreaks)
  end

  if shape and Reorder.Shape(probe) ~= shape then return end
  local entries, items, lists = Parse(probe, tag)
  if not (entries and items and lists) then return end
  if where then
    for _, other in ipairs(items) do other.line = other.line and where[other.line] end
  end
  local shownBefore = entries -- not nil, for the function below that reads it
  local item, target = items[from], items[to]
  if not (item and target) then return end
  for n, other in ipairs(items) do other.n = n end

  -- the item's list, with the lists that run on from it and into it
  local function Joined(a, b)
    if a.owner ~= b.owner or b.open ~= a.close + 1 or not (a.items[1] and b.items[1]) then return false end
    local first = b.items[1].line
    if not (first and a.items[1].line and a.items[#a.items].line) then return false end
    local before = lines[a.items[1].line]:match("^[%s>]*")
    if lines[first]:match("^[%s>]*") ~= before then return false end -- as far in, in the same quote
    for i = ItemEnd(lines, a.items[#a.items].line, first - 1) + 1, first - 1 do
      if not Blank(lines[i]) then return false end
    end
    return true
  end
  local chain, joined = { item.list }, { [item.list] = true }
  local grew = true
  while grew do
    grew = false
    for _, list in ipairs(lists) do
      if not joined[list] then
        if Joined(list, chain[1]) then
          table.insert(chain, 1, list)
          joined[list], grew = true, true
        elseif Joined(chain[#chain], list) then
          chain[#chain + 1] = list
          joined[list], grew = true, true
        end
      end
    end
  end
  while target and not joined[target.list] do target = target.list.owner end
  if not target or target == item then return end

  -- their items, and the order they're to have: the item in the target's place
  local siblings = {}
  for _, list in ipairs(chain) do
    for _, sibling in ipairs(list.items) do siblings[#siblings + 1] = sibling end
  end
  local order, a, t = {}, nil, nil
  for i, sibling in ipairs(siblings) do
    order[i] = i
    if sibling == item then a = i end
    if sibling == target then t = i end
    if not sibling.line or (i > 1 and sibling.line <= siblings[i - 1].line) then return end
  end
  table.insert(order, t, table.remove(order, a))

  -- Each item's lines: from its own to the next item's, and for the last one as far as it
  -- goes, before whatever item comes after the list. The blank lines after an item aren't
  -- its own: they stay between the items, in their place.
  local limit, after = #lines, #items + 1 -- `after`: the first item shown after the list
  for n, other in ipairs(items) do
    if other.entry > chain[#chain].close then
      -- (an item with no line: the list's last item goes on as far as it reads, and the move
      -- is made only if that shows as it should)
      limit, after = (other.line or #lines + 1) - 1, n
      break
    end
  end
  local count = #siblings
  local stop = ItemEnd(lines, siblings[count].line, limit)
  local blocks = {}
  for i, sibling in ipairs(siblings) do
    local last = i < count and siblings[i + 1].line - 1 or stop
    local body = last
    while body > sibling.line and Blank(lines[body]) do body = body - 1 end
    blocks[i] = { first = sibling.line, body = body, last = last }
  end

  -- the lines in their new order; a marker stays at its place in the list, so numbers still count up
  local function Moved(source)
    local out = {}
    for i = 1, blocks[1].first - 1 do out[#out + 1] = source[i] end
    for place, i in ipairs(order) do
      local block, slot = blocks[i], blocks[place]
      local before, _, gap, rest = SplitItem(source[block.first])
      local _, marker = SplitItem(source[slot.first])
      out[#out + 1] = before .. marker .. gap .. rest
      for k = block.first + 1, block.body do out[#out + 1] = source[k] end
      for k = slot.body + 1, slot.last do out[#out + 1] = source[k] end
    end
    for i = stop + 1, #source do out[#out + 1] = source[i] end
    return out
  end

  -- what the library should show: what it showed, with each item's marks in the new order
  local expected = {}
  local function Take(first, last)
    for i = first, last do expected[#expected + 1] = shownBefore[i] end
  end
  Take(1, siblings[1].entry - 1)
  for place, i in ipairs(order) do
    local sibling, following = siblings[i], siblings[i + 1]
    Take(sibling.entry, (following and following.list == sibling.list and following.entry or sibling.list.close) - 1)
    -- a list ends, and the next starts, after as many items as before
    local slot, next = siblings[place], siblings[place + 1]
    if not next or next.list ~= slot.list then
      Take(slot.list.close, (next and next.entry or #entries + 1) - 1)
    end
  end

  local result = Render(Moved(tagged), keepBreaks)
  local shown = Parse(result, tag)
  if not shown or #shown ~= #expected then return end
  for i, entry in ipairs(expected) do
    if shown[i].mark ~= entry.mark or shown[i].piece ~= entry.piece then return end
  end
  -- which item it's shown as now: the one the target was, or as many further on as there
  -- are items in what moved up before it
  local now = target.n
  if t > a then
    now = item.n
    for i = a + 1, t do
      now = now + (siblings[i + 1] and siblings[i + 1].n or after) - siblings[i].n
    end
  end
  local moved = table.concat(Moved(lines), "\n")
  last = { text = moved, breaks = keepBreaks, tag = tag, tagged = Moved(tagged), probe = result }
  return moved, #items, now, Reorder.Shape(result)
end

-- a text whose lines end in CR LF keeps them
function Reorder.Move(text, from, to, keepBreaks, shape)
  if not text:find("\r\n", 1, true) or text:gsub("\r\n", ""):find("\n", 1, true) then
    return Move(text, from, to, keepBreaks, shape) -- none of its lines do, or not all of them
  end
  local moved, count, now, result = Move(text:gsub("\r\n", "\n"), from, to, keepBreaks, shape)
  if moved then return moved:gsub("\n", "\r\n"), count, now, result end
end
