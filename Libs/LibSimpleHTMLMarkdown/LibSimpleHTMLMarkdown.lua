---@diagnostic disable: inject-field
-- LibSimpleHTMLMarkdown: a fork of LibMarkdown-1.0 (Oraibi-MoonGuard, https://github.com/endurantgames/WoW-LibMarkdown)
-- lua implementation of markdown originally from https://github.com/mpeterv/markdown

local  MARKDOWN10 = "LibSimpleHTMLMarkdown-1.0"
local  MARKDOWN10_MINOR = 6
if not LibStub then error(MARKDOWN10 .. " requires LibStub.") end
local  LibMarkdown = LibStub:NewLibrary(MARKDOWN10, MARKDOWN10_MINOR)
if not LibMarkdown then return end

LibMarkdown.name = MARKDOWN10
LibMarkdown.minor = MARKDOWN10_MINOR

-- an older copy's config, kept so the settings AddOns changed in it survive this upgrade
local previous_config, previous_defaults = LibMarkdown.config, LibMarkdown.config_defaults

LibMarkdown.config = {
  [ 'rt1'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_1.PNG:0|t',
  [ 'rt2'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_2.PNG:0|t',
  [ 'rt3'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_3.PNG:0|t',
  [ 'rt4'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_4.PNG:0|t',
  [ 'rt5'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_5.PNG:0|t',
  [ 'rt6'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_6.PNG:0|t',
  [ 'rt7'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_7.PNG:0|t',
  [ 'rt8'             ] = '|TInterface\\TARGETINGFRAME\\UI-RAIDTARGETINGICON_8.PNG:0:|t',
  [ 'emsp'            ] = '|TInterface\\Store\\ServicesAtlas:0:0.75:0:0:1024:1024:1023:1024:1023:1024|t ',
  [ 'ensp'            ] = '|TInterface\\Store\\ServicesAtlas:0:0.25:0:0:1024:1024:1023:1024:1023:1024|t ',
  [ 'em13'            ] = '|TInterface\\Store\\ServicesAtlas:0:0.08:0:0:1024:1024:1023:1024:1023:1024|t ',
  [ 'em14'            ] = " ",
  [ 'nbsp'            ] = '|TInterface\\Store\\ServicesAtlas:0:0.175:0:0:1024:1024:1023:1024:1023:1024|t',
  [ 'thinsp'          ] = '|TInterface\\Store\\ServicesAtlas:0:0.100:0:0:1024:1024:1023:1024:1023:1024|t',
  [ 'strong'          ] = '|cff00dddd',
  ['/strong'          ] = '|r',
  [ 'em'              ] = '|cff00dd00',
  ['/em'              ] = '|r',
  [ 'strong_em'       ] = '|cff80ffd0', -- ***both***, strong and emphasized
  ['/strong_em'       ] = '|r',
  [ 'del'             ] = '|cff808080', -- ~~strikethrough~~; SimpleHTML can't strike text, so it's dimmed
  ['/del'             ] = '|r',
  [ 'mark'            ] = '|cffffff66', -- ==highlight==; SimpleHTML can't color a background, so the text is colored
  ['/mark'            ] = '|r',
  -- ^sup^ and ~sub~ use Unicode superscript and subscript characters when there's one for every
  -- character (digits, + - = ( ), and for sup n and i); otherwise the text is shown in these colors
  ['script_glyphs'    ] = true,
  [ 'sup'             ] = '|cffb0b0b0',
  ['/sup'             ] = '|r',
  [ 'sub'             ] = '|cffb0b0b0',
  ['/sub'             ] = '|r',
  -- Term / : definition (definition lists)
  [ 'dl'              ] = '<p>',
  ['/dl'              ] = '</p><br />',
  [ 'dt'              ] = '|cff00dddd',
  ['/dt'              ] = '|r<br />',
  [ 'dd'              ] = '|TInterface\\Store\\ServicesAtlas:0:1.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['/dd'              ] = '<br />',
  -- > [!NOTE] and the other GitHub alerts: the block, each kind's title line, and each kind's bar,
  -- which starts each line as blockquote_bar does in a quote
  [ 'admonition'      ] = '<p>',
  ['/admonition'      ] = '</p><br />',
  ['admonition_note_bar'      ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:68:147:248|t' ..
                                  '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['admonition_tip_bar'       ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:63:185:80|t' ..
                                  '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['admonition_important_bar' ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:171:125:248|t' ..
                                  '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['admonition_warning_bar'   ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:210:153:34|t' ..
                                  '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['admonition_caution_bar'   ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:248:81:73|t' ..
                                  '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  ['admonition_note'      ] = '|TInterface\\FriendsFrame\\InformationIcon:0|t |cff4493f8Note|r',
  ['admonition_tip'       ] = '|TInterface\\Common\\help-i:0|t |cff3fb950Tip|r',
  ['admonition_important' ] = '|TInterface\\GossipFrame\\AvailableQuestIcon:0|t |cffab7df8Important|r',
  ['admonition_warning'   ] = '|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:0|t |cffd29922Warning|r',
  ['admonition_caution'   ] = '|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t |cfff85149Caution|r',
  -- :shortcode: icons. Add your own with any key in this form.
  [':check:'          ] = '|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t',
  [':white_check_mark:'] = '|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t', -- GitHub's names for it
  [':heavy_check_mark:'] = '|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t',
  [':x:'              ] = '|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t',
  [':question:'       ] = '|TInterface\\RaidFrame\\ReadyCheck-Waiting:0|t',
  [':warning:'        ] = '|TInterface\\DialogFrame\\UI-Dialog-Icon-AlertNew:0|t',
  [':gold:'           ] = '|TInterface\\MoneyFrame\\UI-GoldIcon:0|t',
  [':silver:'         ] = '|TInterface\\MoneyFrame\\UI-SilverIcon:0|t',
  [':copper:'         ] = '|TInterface\\MoneyFrame\\UI-CopperIcon:0|t',
  [':tank:'           ] = '|TInterface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES:0:0:0:0:64:64:0:19:22:41|t',
  [':healer:'         ] = '|TInterface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES:0:0:0:0:64:64:20:39:1:20|t',
  [':dps:'            ] = '|TInterface\\LFGFrame\\UI-LFG-ICON-PORTRAITROLES:0:0:0:0:64:64:20:39:22:41|t',
  [ 'ul'              ] = '<p>',
  ['/ul'              ] = '</p><br />',  -- it's almost always the right right choice to put <br /> after a block level tag
  [ 'ol'              ] = '<p>',
  ['/ol'              ] = '</p><br />',
  [ 'li'              ] = '',
  ['/li'              ] = '<br />',
  -- ['list_marker'      ] = '|TInterface\\MINIMAP\\TempleofKotmogu_ball_purple.PNG:0|t',
  ['list_marker'      ] = '*',
  -- list_marker_2, list_marker_3, ... set the marker for each nesting depth; unset ones use list_marker
  ['list_indent'      ] = '|TInterface\\Store\\ServicesAtlas:0:1.5:0:0:1024:1024:1023:1024:1023:1024|t', -- per depth
  ['task_open'        ] = '|TInterface\\Buttons\\UI-CheckBox-Up:0|t',     -- - [ ] item
  ['task_done'        ] = '|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t', -- - [x] item
  [ 'table'           ] = '<p>', -- an align attribute is added when every column has the same alignment
  ['/table'           ] = '</p><br />',
  [ 'tr'              ] = '',
  ['/tr'              ] = '<br />',
  [ 'th'              ] = '|cff00dddd',
  ['/th'              ] = '|r',
  [ 'td'              ] = '',
  ['/td'              ] = '',
  ['table_sep'        ] = '  |cff808080|||r  ', -- between cells when the columns aren't aligned
  -- A table's columns are aligned when the library can measure its text, which needs the font it's
  -- shown in: a font object, a font object's name, or { file, size, flags }. :SetText() and
  -- :FrameSettings() read these four from the frame. Without a font, or when the table is wider
  -- than table_width, each row is its cells with table_sep between them.
  ['table_font'       ] = false,
  ['table_width'      ] = false, -- the frame's width; false for no limit
  ['table_scale'      ] = false, -- the frame's effective scale; false for UIParent's
  ['table_link_format'] = false, -- the frame's hyperlink format, if it adds to a link's text
  ['table_gap'        ] = 16,    -- the space between aligned columns
  ['table_rule'       ] = '110:110:110', -- the color of the line under the header row; false for none
  [ 'footnote_ref'    ] = '|cff00dddd[', -- around a footnote's number, in the text and in the notes
  ['/footnote_ref'    ] = ']|r',
  [ 'footnotes'       ] = '<hr />',      -- before the notes, at the end of the document
  [ 'footnote'        ] = '<p>',
  ['/footnote'        ] = '</p>',
  [ 'pre'             ] = '<p>|cff66bbbb',
  ['/pre'             ] = '|r</p><br />',
  [ 'code'            ] = '|cff66bbbb',
  ['/code'            ] = '|r',
  ['br'               ] = '<br />',
  -- true: the text's own line breaks are kept, as in chat or a GitHub comment: every line break in
  -- a paragraph is one, and a blank line after a paragraph is an empty line. false: as Markdown,
  -- a line ending in two spaces or a backslash breaks, other lines join, and paragraphs are
  -- stacked without a gap.
  ['hard_breaks'      ] = false,
  -- A blockquote is one block, with a bar at the start of each of its lines (SimpleHTML can't put
  -- one on a line that wraps). Each quote inside a quote adds its own bar.
  [ 'blockquote'      ] = '<p>|cffc0c0c0',
  ['/blockquote'      ] = '|r</p><br />',
  [ 'blockquote_bar'  ] = '|TInterface\\Buttons\\WHITE8X8:0:0.15:0:0:8:8:0:8:0:8:110:110:110|t' ..
                          '|TInterface\\Store\\ServicesAtlas:0:0.5:0:0:1024:1024:1023:1024:1023:1024|t',
  [ 'blockquote_quot' ] = '',
  [ 'blockquote_nested'] = '<br />|cffa8a8a8', -- a quote inside a quote
  ['/blockquote_nested'] = '|r<br />',
  [ 'h1'              ] = '<h1>',
  ['/h1'              ] = '</h1><br />',
  [ 'h2'              ] = '<h2>',
  ['/h2'              ] = '</h2><br />',
  [ 'h3'              ] = '<h3>',
  ['/h3'              ] = '</h3><br />',
  -- SimpleHTML has only h1-h3 and p, and no inline font sizes, so h4-h6 are body-sized lines set
  -- apart by color, as on GitHub. hN_style names the setting whose color wraps the heading's text
  -- (strong for h4, strong_em for h5), so they follow your palette; false for none. To show h4 as
  -- h3 as before: h4 = "<h3>", ["/h4"] = "</h3><br />", h4_style = false.
  [ 'h4'              ] = '<p>',
  ['/h4'              ] = '</p><br />',
  [ 'h4_style'        ] = 'strong',
  [ 'h5'              ] = '<p>',
  ['/h5'              ] = '</p><br />',
  [ 'h5_style'        ] = 'strong_em',
  [ 'h6'              ] = '<p>|cff9d9d9d',
  ['/h6'              ] = '|r</p><br />',
  [ 'h6_style'        ] = false,
  [ 'p'               ] = '<p>',
  ['/p'               ] = '</p>',
  [ 'html'            ] = '<html>',
  ['/html'            ] = '</html>',
  [ 'body'            ] = '<body>',
  ['/body'            ] = '</body>',
  [ 'figcaption'      ] = 'Caption: |cffbbbb00',
  ['/figcaption'      ] = '|r',
} -- beep

-- A newer copy replaces the config table, which would drop every change AddOns made to the
-- older one. Keep a copy of the defaults, and carry over each key whose value an AddOn changed.
-- Minor 2 and earlier kept no copy; their defaults are the same as this version's for every
-- key they had, so a value that differs from this version's default was changed by an AddOn.
LibMarkdown.config_defaults = {}
for k, v in pairs(LibMarkdown.config) do LibMarkdown.config_defaults[k] = v end
if previous_config then
   for k, v in pairs(previous_config) do
      local default
      if previous_defaults then default = previous_defaults[k] else default = LibMarkdown.config[k] end
      if v ~= default then LibMarkdown.config[k] = v end
   end
end

LibMarkdown.entities_list = { "emsp", "ensp", "em13", "nbsp", "em14", "thinsp", }

LibMarkdown.rt_list = { 
  rt1 = { "Star",           },
  rt2 = { "Circle", "Coin", },
  rt3 = { "Diamond",        },
  rt4 = { "Triangle",       },
  rt5 = { "Moon",           },
  rt6 = { "Square",         },
  rt7 = { "Cross", "X",     },
  rt8 = { "Skull",          }, 
}

-- returns the result of mapping the values in table t through the function f
function LibMarkdown.map(t, f, self)
   local out = {}
   for k,v in pairs(t)
   do if   self
      then out[k] = f(self, v, k)
      else out[k] = f(v, k)
      end
   end
   return out
end

-- functional style if statement. (note: no short circuit evaluation)
function LibMarkdown.iff(t, a, b) if t then return a else return b end end

-- splits the text into an array of separate lines.
function LibMarkdown.split(text, sep)
   sep = sep or "\n"
   local lines = {}
   local pos = 1
   while true do
      local b,e = text:find(sep, pos)
      if not b then table.insert(lines, text:sub(pos)) break end
      table.insert(lines, text:sub(pos, b-1))
      pos = e + 1
   end
   return lines end

-- converts tabs to spaces
function LibMarkdown.detab(text)
   -- the pattern below scans every line, so skip text without tabs
   if text ~= nil and text:find("\t", 1, true) then
      local tab_width = 4
      local function rep(match)
         local spaces = -match:len()
         while spaces<1 do spaces = spaces + tab_width end
         return match .. string.rep(" ", spaces)
      end
      text = text:gsub("([^\n]-)\t", rep)
   end
   return text or ""
end

-- applies string.find for every pattern in the list and returns the first match
function LibMarkdown.find_first(s, patterns, index)
   local res = {}
   for _,p in ipairs(patterns) do
      local match = {s:find(p, index)}
      if #match>0 and (#res==0 or match[1] < res[1]) then res = match end
   end
   return unpack(res)
end

-- if a replacement array is specified, the range [start, stop] in the array is replaced
-- with the replacement array and the resulting array is returned. without a replacement
-- array the section of the array between start and stop is returned.
function LibMarkdown.splice(array, start, stop, replacement)
   if replacement then
      -- move the lines after the range once, rather than once for each line removed
      local size, shift = #array, #replacement - (stop - start + 1)
      if shift < 0 then
         for i = stop + 1, size do array[i + shift] = array[i] end
         for i = size + shift + 1, size do array[i] = nil end
      elseif shift > 0 then
         for i = size, stop + 1, -1 do array[i + shift] = array[i] end
      end
      for k, v in ipairs(replacement) do array[start + k - 1] = v end
      return array
   else
      local res = {}
      for i = start,stop do
         table.insert(res, array[i])
      end
      return res
   end
end

-- Replacing a range of lines with one line moves every line after it, which is slow when a long
-- document has many blocks. replace_range instead puts the line at the end of the range and
-- marks the rest of it as removed, and compact_lines takes the marks out, once, at the end.
LibMarkdown.removed_line = { type = "removed", line = "", text = "" }

function LibMarkdown.replace_range(array, start, stop, info)
   for i = start, stop - 1 do array[i] = LibMarkdown.removed_line end
   array[stop] = info
end

function LibMarkdown.compact_lines(array)
   local out = {}
   for _, line in ipairs(array) do
      if line ~= LibMarkdown.removed_line then out[#out + 1] = line end
   end
   return out
end

function LibMarkdown.strip_paragraph_tags(s)
  return s:gsub("</?p.->",""):gsub("<br />%s*$", ""):gsub("^%s*<br />","")
end

-- outdents the text one step.
function LibMarkdown.outdent(text)
   -- text = "\n" .. text
   -- text = text:gsub("\n  ? ? ?", "\n")
   -- text = text:sub(2)
   return text
end

-- indents the text one step.
function LibMarkdown.indent(text)
   -- text = text:gsub("\n", "\n    ")
   text = text:gsub("\n", "\n    ")
   return text
end

-- does a simple tokenization of html data. returns the data as a list of tokens.
-- each token is a table with a type field (which is either "tag" or "text") and
-- a text field (which contains the original token data).
function LibMarkdown.tokenize_html(html)
   local tokens = {}
   local pos = 1
   -- where s next is at or after from. Each search starts where the last one for s ended, so
   -- text with many tags that never end is still read once.
   local known = {}
   local function next_at(s, from)
      local at = known[s]
      if at == false then return nil end
      if not at or at < from then
         at = html:find(s, from, true) or false
         known[s] = at
      end
      return at or nil
   end
   while true do
      -- one search for a tag, a comment, or a <? ?>: a search for each kind reads to the end
      -- of the text for a kind that isn't there, every time
      local start = html:find("<[%a/!$%?]", pos)
      if not start then
         table.insert(tokens, {type="text", text=html:sub(pos)})
         break
      end
      if start ~= pos then table.insert(tokens, {type="text", text = html:sub(pos, start-1)}) end

      local stop
      if html:match("^<!%-%-", start) then
         stop = next_at("-->", start)
         stop = stop and stop + 2
      elseif html:match("^<%?", start) then
         stop = next_at("?>", start)
         stop = stop and stop + 1
      else
         -- a tag ends at the next >, unless another < comes first
         stop = next_at(">", start)
         local open = stop and next_at("<", start + 1)
         if open and open < stop then stop = nil end
      end
      if not stop then
         -- error("could not match html tag " .. html:sub(start,start+30))
         table.insert(tokens, {type="text", text=html:sub(start, start)})
         pos = start + 1
      else
         table.insert(tokens, {type="tag", text=html:sub(start, stop)})
         pos = stop + 1
      end
   end
   return tokens
end

----------------------------------------------------------------------
-- hash
----------------------------------------------------------------------

-- this is used to "hash" data into alphanumeric strings that are unique
-- in the document. (note that this is not cryptographic hash, the hash
-- function is not one-way.) the hash procedure is used to protect parts
-- of the document from further processing.

LibMarkdown.hash = {
   -- has the hash been inited.
   inited = false,

   -- the unique string prepended to all hash values. this is to ensure
   -- that hash values do not accidently coincide with an actual existing
   -- string in the document.
   identifier = "",

   -- counter that counts up for each new hash instance.
   counter = 0,

   -- hash table.
   table = {}
}

-- inits hashing. creates a hash_identifier that doesn't occur anywhere
-- in the text.
function LibMarkdown.init_hash(self, text)
   self.hash.inited = true
   self.hash.identifier = ""
   self.hash.counter = 0
   self.hash.table = {}

   local s = "hash"
   local counter = 0
   local id
   while true do
      id  = s .. counter
      if not text:find(id, 1, true) then break end
      counter = counter + 1
   end
   self.hash.identifier = id
end

-- returns the hashed value for s.
function LibMarkdown.hash_func(self, s)
   assert(self.hash.inited)
   if not self.hash.table[s] then
      self.hash.counter = self.hash.counter + 1
      local id = self.hash.identifier .. self.hash.counter .. "x"
      self.hash.table[s] = id
   end
   return self.hash.table[s]
end

----------------------------------------------------------------------
-- protection
----------------------------------------------------------------------

-- the protection module is used to "protect" parts of a document
-- so that they are not modified by subsequent processing steps.
-- protected parts are saved in a table for later unprotection

-- protection data
LibMarkdown.pd = {
   -- saved blocks that have been converted
   blocks = {},

   -- block level tags that will be protected
   tags = {"p", "div", "h1", "h2", "h3", "h4", "h5", "h6", "blockquote",
   "pre", "table", "dl", "ol", "ul", "script", "noscript", "form", "fieldset",
   "iframe", "math", "ins", "del"}
}

-- pattern for matching a block tag that begins and ends in the leftmost
-- column and may contain indented subtags, i.e.
-- <div>
--    a nested block.
--    <div>
--        nested data.
--     </div>
-- </div>
function LibMarkdown.block_pattern(tag)
   return "\n<" .. tag .. ".-\n</" .. tag .. ">[ \t]*\n"
end

-- pattern for matching a block tag that begins and ends with a newline
function LibMarkdown.line_pattern(tag)
   return "\n<" .. tag .. ".-</" .. tag .. ">[ \t]*\n"
end

-- protects the range of characters from start to stop in the text and
-- returns the protected string.
function LibMarkdown.protect_range(self, text, start, stop)
   local s = text:sub(start, stop)
   local h = self:hash_func(s)
   self.pd.blocks[h] = s
   text = text:sub(1,start) .. h .. text:sub(stop)
   return text
end

-- protect every part of the text that matches any of the patterns. the first
-- matching pattern is protected first, etc.
function LibMarkdown.protect_matches(self, text, patterns)
   -- One pass over the text: each pattern's next match is searched for again only once the
   -- pass has gone by it (a pattern that isn't in the text reads to its end), and the text is
   -- put together once at the end.
   local out, pos, found = {}, 1, {}
   while true do
      local start, stop
      for i, pattern in ipairs(patterns) do
         local match = found[i]
         if match == nil or (match and match[1] < pos) then
            local a, b = text:find(pattern, pos)
            match = a and { a, b } or false
            found[i] = match
         end
         if match and (not start or match[1] < start) then start, stop = match[1], match[2] end
      end
      if not start then break end
      -- as protect_range: the match is kept whole, between the newlines it starts and ends with
      local s = text:sub(start, stop)
      local h = self:hash_func(s)
      self.pd.blocks[h] = s
      out[#out + 1] = text:sub(pos, start)
      out[#out + 1] = h
      pos = stop
   end
   if pos == 1 then return text end
   out[#out + 1] = text:sub(pos)
   return table.concat(out)
end

-- protects blocklevel tags in a run of text that has no code fences
function LibMarkdown.protect_html(self, text)
   -- first protect potentially nested block tags
   text = self:protect_matches(text, LibMarkdown.map(self.pd.tags, self.block_pattern))
   -- then protect block tags at the line level.
   text = self:protect_matches(text, LibMarkdown.map(self.pd.tags, self.line_pattern))
   -- protect <hr> and comment tags
   text = self:protect_matches(text, {"\n<hr[^>]->[ \t]*\n"})
   text = self:protect_matches(text, {"\n<!%-%-.-%-%->[ \t]*\n"})
   return text
end

-- protects blocklevel tags in the specified text. html inside ``` fences is code, so each
-- run of lines between fences is protected on its own and the fenced lines are left alone.
function LibMarkdown.protect(self, text)
   local out, run, fence = {}, {}, nil
   local function flush()
      if #run > 0 then
         -- the block patterns need a newline before and after each block
         local s = self:protect_html("\n" .. table.concat(run, "\n") .. "\n")
         table.insert(out, s:sub(2, -2))
         run = {}
      end
   end
   for _, line in ipairs(LibMarkdown.split(text)) do
      local opens = not fence and LibMarkdown.fence_open(line)
      if fence or opens then
         flush()
         table.insert(out, line)
         if opens then fence = opens
         elseif LibMarkdown.fence_closes(line, fence) then fence = nil end
      else
         table.insert(run, line)
      end
   end
   flush()
   return table.concat(out, "\n")
end

-- returns true if the string s is a hash resulting from protection
function LibMarkdown.is_protected(self, s)
   return self.pd.blocks[s]
end

-- unprotects the specified text by expanding all the nonces
function LibMarkdown.unprotect(self, text)
   for k,v in pairs(self.pd.blocks) do
      v = v:gsub("%%", "%%%%")
      text = text:gsub(k, v)
   end
   return text
end


----------------------------------------------------------------------
-- block transform
----------------------------------------------------------------------

-- the block transform functions transform the text on the block level.
-- they work with the text as an array of lines rather than as individual
-- characters.

-- returns true if the line is a ruler of (char) characters.
-- the line must contain at least three char characters and contain only spaces and
-- char characters.
function LibMarkdown.is_ruler_of(line, char)
   if not line:match("^[ %" .. char .. "]*$") then return false end
   if not line:match("%" .. char .. ".*%" .. char .. ".*%" .. char) then return false end
   return true
end

-- returns the fence (its run of ``` or ~~~) if line opens a fenced code block. A backtick
-- fence's info string can't contain a backtick, so ```code``` on one line isn't a fence.
function LibMarkdown.fence_open(line)
   return line:match("^ ? ? ?(```+)[^`]*$") or line:match("^ ? ? ?(~~~+)")
end

-- true if line closes the block that fence opened: the same character, at least as many times
function LibMarkdown.fence_closes(line, fence)
   local run = line:match("^ ? ? ?(" .. fence:sub(1, 1) .. "+)[ \t]*$")
   return run ~= nil and #run >= #fence
end

-- identifies the block level formatting present in the line. Fenced code is tracked in
-- self.fence, the open fence, between calls.
function LibMarkdown.classify(self, line)
   local info = {line = line, text = line}

   if self.fence then
      if LibMarkdown.fence_closes(line, self.fence) then
         info.type = "backticks"
         info.outdented = ""
         self.fence = nil
      else
         info.type = "indented"
         info.outdented = line
      end
      return info
   end

   local fence = LibMarkdown.fence_open(line)
   if fence then
      info.type = "backticks"
      info.outdented = ""
      self.fence = fence
      return info
   end

   if line:match("^%^$") then
      info.type = "eob"
      info.text = ""
      return info
   end

   if line:match("^    ") then
      info.type = "indented"
      info.outdented = line:gsub("^    ","")
      return info
   end

   for _,c in ipairs({'*', '-', '_', '='}) do
      if LibMarkdown.is_ruler_of(line, c) then
         info.type = "ruler"
         info.ruler_char = c
         return info
      end
   end

   if line == "" then
      info.type = "blank"
      return info
   end

   -- an ATX heading needs a space after its #s, so #hashtag stays text. A closing run of #s
   -- needs one before it, so "# C#" keeps its #.
   local hashes, rest = line:match("^(#+)(.*)$")
   if hashes and (rest == "" or rest:match("^[ \t]")) then
      local text = rest:gsub("^[ \t]+", ""):gsub("[ \t]+#+[ \t]*$", ""):gsub("[ \t]+$", "")
      if text:match("^#+$") then text = "" end
      info.type = "header"
      info.level = math.min(hashes:len(), 3)
      info.raw_level = math.min(hashes:len(), 6)
      info.text = text
      return info
   end

   -- ordered items keep the delimiter typed after their number, "." or ")". "i]" marks a
   -- Roman numeral (to tell it from the letter i), and is shown as "i."
   if                      line:match("^ ? ? ?(%d+)[%.%)][ \t]+(.+)") then
      local number, delim, text = line:match("^ ? ? ?(%d+)([%.%)])[ \t]+(.+)")
      info.type = "list_item"
      info.list_type = "numeric"
      info.number = number
      info.delim = delim
      info.text = text
      return info
   end

   if                      line:match("^ ? ? ?([ivxIVX]+)[%.%]][ \t]+(.*)") then
      local number, text = line:match("^ ? ? ?([ixvIVX]+)[%.%]][ \t]*(.*)")
      info.type = "list_item"
      info.list_type = "roman_numeric"
      info.number = number
      info.delim = "."
      info.text = text
      return info
   end

   if                      line:match("^ ? ? ?(%a)[%.%)][ \t]+(.*)") then
      local number, delim, text = line:match("^ ? ? ?(%a)([%.%)])[ \t]*(.*)")
      info.type = "list_item"
      info.list_type = "alphanumeric"
      info.number = number
      info.delim = delim
      info.text = text
      return info
   end

   if line:match("^ ? ? ?([%*%+%-])[ \t]+(.+)") then
      local bullet, text = line:match("^ ? ? ?([%*%+%-])[ \t]+(.+)")
      info.type = "list_item"
      info.list_type = "bullet"
      info.bullet = bullet
      info.text= text
      return info
   end

   -- > and one space are the marker; more spaces belong to the quote (">     code" is code)
   if line:match("^ ? ? ?>") then
      info.type = "blockquote"
      info.text = line:match("^ ? ? ?> ?(.*)")
      return info
   end

   -- ": text" under a term line defines it (definition lists, as in PHP Markdown Extra and Pandoc)
   if line:match("^ ? ? ?:[ \t]+%S") then
      info.type = "definition"
      info.text = line:match("^ ? ? ?:[ \t]+(.-)%s*$")
      return info
   end

   if self:is_protected(line) then
      info.type = "raw"
      info.html = self:unprotect(line)
      return info
   end

   info.type = "normal"
   return info
end

-- classifies each line in order. classify tracks code fences in self.fence, and self is
-- the library object every AddOn shares, so each pass starts with no fence open and clears
-- it after: an unclosed ``` can't turn the next document into a code block.
function LibMarkdown.classify_lines(self, lines)
   local out = {}
   self.fence = nil
   for i, line in ipairs(lines) do
      local info = self:classify(line)
      if info.type == "list_item" then
         -- the marker's indent, and the column its text starts at, place nested items
         info.indent = #line:match("^ *")
         info.content_indent = #(line:match("^ *%S+[ \t]+") or line)
      end
      out[i] = info
   end
   self.fence = nil
   return out
end

-- returns a heading's text without a trailing {#id}, and the id (nil if there isn't one).
-- SimpleHTML can't scroll to a heading, so the id isn't in the html: a [link](#id) passes "#id"
-- to the frame's hyperlink handler, and :GetHeadings() lists each heading's id.
function LibMarkdown.heading_id(text)
   local before, id = text:match("^(.-)%s*{#([%w_%-%.:]+)}%s*$")
   if before then return before, id end
   return text
end

-- a GitHub-style id for a heading: lowercase, punctuation removed, spaces as hyphens
function LibMarkdown.heading_slug(text)
   local s = text:gsub("%[(.-)%]%b()", "%1"):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
   return (s:lower():gsub("[^%w%s%-_\128-\255]", ""):gsub("%s", "-"))
end

-- returns the document's headings in order, outside lists and quotes, as tables of level (1 to
-- 6, as written), text (the markdown, without its {#id}), and id: its {#id}, or a slug made from
-- its text, numbered -1, -2, ... where two would be the same. Use it to build a table of contents,
-- or to act on a [link](#id) in a hyperlink handler.
function LibMarkdown.GetHeadings(self, text)
   if type(text) == "table" then text = table.concat(text, "\n") end
   local lines = LibMarkdown.split(self:cleanup(text or ""))
   lines = self:headers(self:classify_lines(lines))
   local out, used = {}, {}
   for _, line in ipairs(lines) do
      if line.type == "header" then
         local heading, id = LibMarkdown.heading_id(line.text)
         if not id then
            local slug = LibMarkdown.heading_slug(heading)
            id, used[slug] = slug, (used[slug] or -1) + 1
            if used[slug] > 0 then id = slug .. "-" .. used[slug] end
         end
         table.insert(out, { level = line.raw_level or line.level, text = heading, id = id })
      end
   end
   return out
end

-- find headers consisting of a paragraph followed by a ruler of - or = and converts them to
-- header entries. every line of the paragraph is part of the heading.
function LibMarkdown.headers(self, array)
   local i = 1
   while i <= #array - 1 do
      if array[i].type  == "normal" and array[i+1].type == "ruler" and
         (array[i+1].ruler_char == "-" or array[i+1].ruler_char == "=") then
         local first = i
         while first > 1 and array[first-1].type == "normal" do first = first - 1 end
         local text = {}
         for k = first, i do table.insert(text, array[k].line) end
         local info = { type = "header", line = table.concat(text, "\n") }
         info.text = info.line
         info.level = LibMarkdown.iff(array[i+1].ruler_char == "=", 1, 2)
         array = LibMarkdown.splice(array, first, i+1, {info})
         i = first
      end
      i = i + 1
   end
   return array
end

-- forward declarations
-- local self.block_transform, self.span_transform, self.encode_code

-- true if lines[k] is blank and there's more than blank lines after it
local function blank_then_more(lines, k)
   if not (lines[k] and lines[k].type == "blank") then return false end
   for j = k + 1, #lines do
      if lines[j].type ~= "blank" then return true end
   end
   return false
end

-- convert lines to html code
function LibMarkdown.blocks_to_html(self, lines, no_paragraphs)
   local out = {}
   local i = 1
   -- a ": definition" line that didn't follow a term is text
   for _, line in ipairs(lines) do
      if line.type == "definition" then line.type = "normal" end
   end
   while i <= #lines do
      local line = lines[i]
      if line.type == "ruler" then
         table.insert(out, "<hr />")
      elseif line.type == "raw" then
         table.insert(out, line.html)
      elseif line.type == "normal" then
         local s = line.line

         while i+1 <= #lines and lines[i+1].type == "normal" do
            i = i + 1
            s = s .. "\n" .. lines[i].line
         end

         if no_paragraphs then
            table.insert(out, self:span_transform(s))
         else
            local html = self.config["p"] .. self:span_transform(s) .. self.config["/p"]
            -- with hard_breaks, the blank line after a paragraph is shown. (Not in a list or a
            -- quote, which keep their paragraphs apart themselves.)
            if self.config.hard_breaks and (self.list_depth or 0) == 0 and (self.quote_depth or 0) == 0
               and blank_then_more(lines, i + 1) then
               html = html .. self.config.br
            end
            table.insert(out, html)
         end
      elseif line.type == "header" then
         local text = self:span_transform((LibMarkdown.heading_id(line.text)))
         local level = line.raw_level or line.level
         local style = self.config["h" .. level .. "_style"]
         if style then text = self.config[style] .. text .. self.config["/" .. style] end
         table.insert(out, self.config["h" .. level] .. text .. self.config["/h" .. level])
      elseif line.type == "eob" then
         -- the ^ that ends a list isn't shown
      else
         table.insert(out, line.line)
      end
      i = i + 1
   end
   return out
end

-- find list blocks and convert them to protected data blocks
-- returns the value of a Roman numeral of i, v, and x, or nil
function LibMarkdown.roman_value(s)
   local values = { i = 1, v = 5, x = 10 }
   local total, prev = 0, 0
   for k = #s, 1, -1 do
      local v = values[s:sub(k, k)]
      if not v then return nil end
      if v < prev then total = total - v else total = total + v; prev = v end
   end
   return total
end

-- true if the items are a letter or Roman numeral list, and not text such as "A. Lincoln was
-- president." or "I. M. Pei": there are at least two items, and each one's letter or numeral
-- follows the one before (a, b, c or i, ii, iii, in either case). Other lists are always lists.
function LibMarkdown.plausible_list(items)
   local list_type = items[1][1].list_type
   if list_type ~= "alphanumeric" and list_type ~= "roman_numeric" then return true end
   if #items < 2 then return false end
   for k = 2, #items do
      local a, b = items[k-1][1].number, items[k][1].number
      if not (a and b) then return false end
      a, b = a:lower(), b:lower()
      local ra, rb = LibMarkdown.roman_value(a), LibMarkdown.roman_value(b)
      local letters = #a == 1 and #b == 1 and b:byte() == a:byte() + 1
      if not (letters or (ra and rb and rb == ra + 1)) then return false end
   end
   return true
end

-- splits a list's lines into one array per item. an item indented at least two spaces past the
-- current item's marker is nested in it.
function LibMarkdown.split_list_items(arr)
   local acc = {arr[1]}
   local res = {}
   local parent = arr[1]
   for i=2,#arr do
      if arr[i].type == "list_item" and arr[i].indent < parent.indent + 2 then
         table.insert(res, acc)
         acc = {arr[i]}
         parent = arr[i]
      else
         table.insert(acc, arr[i])
      end
   end
   table.insert(res, acc)
   return res
end

function LibMarkdown.lists(self, array, sublist)
   local function process_list(arr)
      local function any_blanks(arr)
         for i = 1, #arr do
            if arr[i].type == "blank" then return true end
         end
         return false
      end

      local depth = self.list_depth or 0

      local function process_list_item(lines, block)
         while lines[#lines].type == "blank" do
            table.remove(lines)
         end
         local first = lines[1]
         local number = first.number

         -- continuation lines lose the indent up to the item's text, so a nested list or an
         -- indented code block is read relative to the item
         local itemtext = first.text
         for i=2,#lines do
            local line = lines[i].line
            local strip = math.min(#line:match("^ *"), first.content_indent)
            itemtext = itemtext .. "\n" .. line:sub(strip + 1)
         end

         -- - [ ] and - [x] are task list items
         local task
         local box, rest = itemtext:match("^%[([ xX])%][ \t]+(.*)$")
         if box then
            task = self.config[box == " " and "task_open" or "task_done"]
            itemtext = rest
         end

         local function format_item(text)
            local marker = number and (number .. (first.delim or ".")) or
                           self.config["list_marker_" .. (depth + 1)] or self.config["list_marker"]
            if task then marker = number and (marker .. self.config["ensp"] .. task) or task end
            return '    ' ..
                   string.rep(self.config["list_indent"], depth) ..
                   self.config[number and "emsp" or "ensp"] ..
                   self.config.li ..
                   marker ..
                   self.config["ensp"]  ..
                   text ..
                   self.config["/li"]
         end

         self.list_depth = depth + 1
         if block then
            itemtext = self:block_transform(itemtext, true)
            -- the item's later paragraphs (and code) start under its text, not at the left edge.
            -- A nested list, which starts with a line break, and a nested item's paragraphs,
            -- which start with their own indent, are already indented.
            local unit = self.config["list_indent"]
            local indent = string.rep(unit, depth + 1)
            local blocks = itemtext
            itemtext = blocks:gsub("</p>(%s*)<p>()", function(space, after)
               -- an aligned table indents each of its rows itself
               if self.grid_mark and blocks:find(self.grid_mark, after, true) == after then return nil end
               if blocks:find("^%s*<br />", after) or blocks:sub(after, after + #unit - 1) == unit then return nil end
               return "</p>" .. space .. "<p>" .. indent
            end)
         else
            local sub = LibMarkdown.split(itemtext)
            sub = self:classify_lines(sub)
            sub = self:lists(sub, true)
            sub = self:blocks_to_html(sub, true)
            itemtext = table.concat(sub, "\n")
         end
         self.list_depth = depth
         return format_item(itemtext)
      end

      local block_list = any_blanks(arr)
      local items = LibMarkdown.split_list_items(arr)
      local out = {}

      for _, item in ipairs(items) do
         out[#out + 1] = process_list_item(item, block_list) .. "\n"
      end
      out = table.concat(out)
      -- a nested list starts on the line after its parent item's text
      if depth > 0 then out = self.config.br .. "\n" .. out end

      if arr[1].list_type == "numeric" or arr[1].list_type == "alphanumeric" or
         arr[1].list_type == "roman_numeric" 
          then
         -- return "<ol>\n" .. out .. "</ol>"
         return self.config.ol .. "\n" .. out .. "\n" .. self.config["/ol"]
      else
         -- return "<ul>\n" .. out .. "</ul>"
         return self.config.ul .. "\n" .. out .. "\n" .. self.config["/ul"] .. "\n"
      end

   end

   -- finds the range of lines composing the first list in the array. a list
   -- starts with (^ list_item) or (blank list_item) and ends with
   -- (blank* $) or (blank normal).
   --
   -- a sublist can start with just (list_item) does not need a blank...
  --
   local function find_list(array, sublist, from)
      local function find_list_start(array, sublist)
         if from == 1 and array[1].type == "list_item" then return 1 end
         if sublist then
            for i = from, #array do
               if array[i].type == "list_item" then return i end
            end
         else
            -- a list starts after a blank line, a ^, a heading, a rule, or an html block. As in
            -- CommonMark, it can also start right after a paragraph line if it's a bullet list or
            -- starts at 1, so a line like "2. is the answer" stays part of its paragraph.
            local after = { blank = true, eob = true, header = true, ruler = true, raw = true }
            for i = from, #array-1 do
               local cur, nxt = array[i], array[i+1]
               if nxt.type == "list_item" and (after[cur.type] or (cur.type == "normal" and
                  (nxt.list_type == "bullet" or (nxt.list_type == "numeric" and nxt.number == "1")))) then
                  return i+1
               end
            end
         end
         return nil
      end
      -- the list goes on through its items and the lines indented under them. After a blank line,
      -- it goes on with another item, or a line indented as far as the last item's text (a
      -- paragraph, code, or rule that belongs to that item). An unindented rule or heading ends it.
      local function find_list_end(array, start)
         local pos = #array
         local content_indent = array[start].content_indent or 2
         for i = start, #array-1 do
            local cur, nxt = array[i], array[i+1]
            if cur.type == "list_item" and cur.indent < array[start].indent + 2 then
               content_indent = cur.content_indent
            end
            local nxt_indent = #nxt.line:match("^ *")
            if cur.type == "eob"
               then return i-1
            elseif (nxt.type == "ruler" or nxt.type == "header") and nxt_indent < content_indent then
               pos = i
               break
            elseif
               cur.type == "blank" and nxt.type ~= "list_item"
               and nxt.type ~= "indented" and nxt.type ~= "blank"
               and nxt_indent < content_indent then
               pos = i-1
               break
            end
         end
         while pos > start and array[pos].type == "blank" do
            pos = pos - 1
         end
         return pos
      end

      local start = find_list_start(array, sublist)
      if not start then return nil end
      return start, find_list_end(array, start)
   end

   -- the search goes on from the last list found: nothing before it can become one
   local from = 1
   while true do
      local start, stop = find_list(array, sublist, from)
      if not start then break end
      local lines = LibMarkdown.splice(array, start, stop)
      if LibMarkdown.plausible_list(LibMarkdown.split_list_items(lines)) then
         local text = process_list(lines)
         local info = {
            line = text,
            type = "raw",
            html = text
         }
         LibMarkdown.replace_range(array, start, stop, info)
         from = stop
      else
         -- not a list after all: its first line is text, and the search goes on after it
         array[start].type = "normal"
         from = start
      end
   end
   array = LibMarkdown.compact_lines(array)

   -- convert any remaining list items to normal
   for _,line in ipairs(array) do
      if line.type == "list_item" then line.type = "normal" end
   end

   return array
end

-- find and convert blockquote markers.
function LibMarkdown.blockquotes(self, lines)
   local function find_blockquote(lines, from)
      local start
      for i = from, #lines do
         if lines[i].type == "blockquote" then
            start = i
            break
         end
      end
      if not start then return nil end

      -- a quote goes on through its > lines (a line of just > is an empty line in it) and text
      -- lines right after them. A blank line ends it, so two quotes with a blank line between
      -- them are two quotes.
      local stop = #lines
      for i = start+1, #lines do
         if lines[i].type ~= "blockquote" and lines[i].type ~= "normal" then
            stop = i-1 break
         end
      end
      return start, stop
   end

   local function process_blockquote(lines)
      -- the quote's lines are markdown of their own, one per line, so a "> " line can hold a
      -- list or heading and consecutive lines join with a space. They're read as they are
      -- outside a quote: nothing is escaped before the quote's blocks are known.
      local texts = {}
      for i, line in ipairs(lines) do texts[i] = line.text end
      local depth = self.quote_depth or 0

      -- GitHub's alerts: a quote whose first line is [!NOTE], [!TIP], [!IMPORTANT], [!WARNING],
      -- or [!CAUTION] is shown as that kind's title line (an icon and a name), then its text
      local kind = depth == 0 and texts[1]:match("^%[!(%a+)%]%s*$")
      local title = kind and self.config["admonition_" .. kind:lower()]
      if title then table.remove(texts, 1) end

      self.quote_depth = depth + 1
      local in_list = self.quote_in_list
      self.quote_in_list = in_list or (self.list_depth or 0) > 0
      local bt = self:block_transform(table.concat(texts, "\n"))
      self.quote_depth, self.quote_in_list = depth, in_list

      -- the quote is one block: a heading in it is a line in the strong color, and its
      -- paragraphs are kept apart by an empty line
      bt = bt:gsub("<h%d[^>]*>(.-)</h%d>", function(heading)
         return self.config.strong .. heading .. self.config["/strong"]
      end)
      bt = bt:gsub("</p>%s*<p[^>]*>", "<br />" .. self.config.nbsp .. "<br />")
      bt = LibMarkdown.strip_paragraph_tags(bt)

      -- each line starts with the bar. Line breaks that would leave a line with only a bar on it
      -- (around a list, say) are one break; the empty line between paragraphs has a space in it.
      local function barred(text, bar)
         local n
         repeat text, n = text:gsub("<br%s*/>%s*<br%s*/>", "<br />") until n == 0
         text = text:gsub("^%s*<br%s*/>", ""):gsub("<br%s*/>%s*$", "")
         return bar .. text:gsub("<br%s*/>", "<br />" .. bar)
      end

      local function wrap(text)
         if title then
            local bar = self.config["admonition_" .. kind:lower() .. "_bar"] or self.config.blockquote_bar
            return self.config.admonition .. barred(text, bar) .. self.config["/admonition"]
         end
         text = barred(text, self.config.blockquote_bar)
         -- a quote inside a quote is part of the outer one, on lines of its own; the outer quote
         -- adds its bar in front of the inner one's
         if depth > 0 then
            return self.config.blockquote_nested .. text .. self.config["/blockquote_nested"]
         end
         return self.config.blockquote .. text .. self.config["/blockquote"]
      end

      if title then bt = title .. self.config.br .. bt end
      -- An image is a block of its own, which ends the quote's block. The text before it and
      -- the text after it are each a quote, so both have the quote's color and bar. (An image
      -- is a hash by now; one typed as an <img> tag becomes one here.)
      bt = bt:gsub("<img[^>]*>", function(image) return self:add_escape(image) end)
      if not next(self.image_hashes) then return wrap(bt) end
      local out, pos = {}, 1
      local gap = self.config.nbsp
      local function add(text)
         -- without the empty lines that kept the image apart from the text around it
         local before
         repeat
            before = text
            text = text:gsub("^%s*<br%s*/>", ""):gsub("<br%s*/>%s*$", ""):gsub("^%s+", ""):gsub("%s+$", "")
            if gap ~= "" and text:sub(1, #gap) == gap then text = text:sub(#gap + 1) end
            if gap ~= "" and text:sub(-#gap) == gap then text = text:sub(1, -#gap - 1) end
         until text == before
         if text ~= "" then out[#out + 1] = wrap(text) end
      end
      for start, hash, after in bt:gmatch("()(" .. self.hash.identifier .. "%d+x)()") do
         if self.image_hashes[hash] then
            add(bt:sub(pos, start - 1))
            out[#out + 1] = hash
            pos = after
         end
      end
      if pos == 1 then return wrap(bt) end
      add(bt:sub(pos))
      return table.concat(out)
   end

   local from = 1
   while true do
      local start, stop = find_blockquote(lines, from)
      if not start then break end
      from = stop + 1
      local text = process_blockquote(LibMarkdown.splice(lines, start, stop))
      local info = {
         line = text,
         type = "raw",
         html = text
      }
      LibMarkdown.replace_range(lines, start, stop, info)
   end
   return LibMarkdown.compact_lines(lines)
end

-- find and convert codeblocks.
function LibMarkdown.codeblocks(self, lines)
   local function find_codeblock(lines, from)
      local start
      for i = from, #lines do
         local line = lines[i]
         if line.type == "backticks" then start = i break
         elseif line.type == "indented" then start = i
         break end
      end
      if not start then return nil end

      -- a fenced block runs to its closing fence, or to the end if it's never closed
      if lines[start].type == "backticks" then
         for i = start+1, #lines do
            if lines[i].type == "backticks" then return start, i end
         end
         return start, #lines
      end

      -- an indented block runs to the last indented line before a line that isn't blank
      local stop = start
      for i = start+1, #lines do
         if lines[i].type == "indented" then stop = i
         elseif lines[i].type ~= "blank" then break end
      end
      return start, stop
   end

   local function process_codeblock(lines)
      local raw = LibMarkdown.detab(self:encode_code(LibMarkdown.outdent(lines[1].outdented))) 
      for i = 2,#lines do
         raw = raw .. "\n<br />" .. LibMarkdown.detab(self:encode_code(LibMarkdown.outdent(lines[i].outdented)))
      end
      --- return "<pre><code>" .. raw .. "\n</code></pre>"
      return raw
   end

   local from = 1
   while true do
      local start, stop = find_codeblock(lines, from)
      if not start then break end
      from = stop + 1
      local text = process_codeblock(LibMarkdown.splice(lines, start, stop))
      -- the fence lines themselves are empty; their line breaks are stripped
      text = LibMarkdown.strip_paragraph_tags(text):gsub("  ", self.config.emsp)
      text = self.config.pre .. text .. self.config["/pre"]
      local info = {
         line = text,
         type = "raw",
         html = text
      }
      LibMarkdown.replace_range(lines, start, stop, info)
   end
   return LibMarkdown.compact_lines(lines)
end

-- In a table row, marks the | of each UI escape sequence (as \3) so it doesn't end a cell: a
-- color code, a |r after one, and the sequences with data and an end (|T...|t, |A...|a,
-- |H...|h and the |h after its text, |K...|k, |W...|w). Any other | ends a cell, as a |n or a
-- |r with no color before it does: |r|n| is a row of the cells r and n.
function LibMarkdown.guard_table_sequences(s)
   if not s:find("|", 1, true) then return s end
   local out, pos, colors, link = {}, 1, 0, false
   while true do
      local bar = s:find("|", pos, true)
      if not bar then break end
      out[#out + 1] = s:sub(pos, bar - 1)
      local letter = s:sub(bar + 1, bar + 1)
      local close = LibMarkdown.ui_escape_ends[letter]
      local _, stop = s:find("^|[cC]%x%x%x%x%x%x%x%x", bar)
      if not stop then _, stop = s:find("^|[cC][nN][%w_]+:", bar) end
      if stop then
         colors = colors + 1
         out[#out + 1] = "\3" .. s:sub(bar + 1, stop)
      elseif (letter == "r" or letter == "R") and colors > 0 then
         colors, stop = colors - 1, bar + 1
         out[#out + 1] = "\3" .. letter
      elseif letter == "h" and link then
         link, stop = false, bar + 1
         out[#out + 1] = "\3h"
      else
         if close then _, stop = s:find("^|" .. letter .. "[^|]+|" .. close:sub(2), bar) end
         if stop then
            link = link or letter == "H"
            out[#out + 1] = "\3" .. s:sub(bar + 1, stop - 2) .. "\3" .. close:sub(2)
         else
            stop = bar
            out[#out + 1] = "|"
         end
      end
      pos = stop + 1
   end
   out[#out + 1] = s:sub(pos)
   return table.concat(out)
end

-- splits a table row into its trimmed cells. Outer pipes are optional; \| is a pipe in a cell,
-- and so is a | inside a `code span` or a UI escape sequence.
function LibMarkdown.split_table_row(line)
   local s = line:gsub("\\|", "\1")
   -- code spans show a | as itself (encode_code doubles it), other text needs || for one
   s = s:gsub("(`+)(.-)%1", function(ticks, code) return ticks .. code:gsub("[|\1]", "\2") .. ticks end)
   s = LibMarkdown.guard_table_sequences(s)
   s = s:match("^%s*(.-)%s*$")
   if s:sub(1, 1) == "|" then s = s:sub(2) end
   if s:sub(-1) == "|" then s = s:sub(1, -2) end
   local cells = {}
   for cell in (s .. "|"):gmatch("([^|]*)|") do
      cells[#cells + 1] = (cell:match("^%s*(.-)%s*$"):gsub("\1", "||"):gsub("[\2\3]", "|"))
   end
   return cells
end

-- returns each column's alignment ("left", "center", "right", or false) if line is a table's
-- delimiter row, such as |---|:---:|
function LibMarkdown.table_alignments(line)
   if not line:find("|", 1, true) or not line:find("-", 1, true) then return nil end
   local aligns = {}
   for i, cell in ipairs(LibMarkdown.split_table_row(line)) do
      if not cell:match("^:?%-+:?$") then return nil end
      local left, right = cell:sub(1, 1) == ":", cell:sub(-1) == ":"
      aligns[i] = (left and right and "center") or (right and "right") or (left and "left") or false
   end
   return aligns
end

-- Aligned columns. SimpleHTML can't lay out columns, but the game can measure text, so each cell
-- is padded to its column's width with transparent textures of a width in pixels.

-- returns the file, size, and flags of a table_font setting, or nil if it isn't a font
function LibMarkdown.resolve_font(font)
   if type(font) == "string" then font = _G[font] end
   if type(font) ~= "table" then return nil end
   local file, size, flags
   if font.GetFont then file, size, flags = font:GetFont() else file, size, flags = font[1], font[2], font[3] end
   if not file or not size or size <= 0 then return nil end
   return file, size, flags or ""
end

-- the scale tables are measured at. Glyphs are placed on whole screen pixels, so a text's width
-- isn't quite the same at every scale.
function LibMarkdown.table_scale(config)
   return config.table_scale or (UIParent and UIParent:GetEffectiveScale()) or 1
end

-- returns the width of text (with its UI escape sequences) in a font at a scale, or nil if it
-- can't be measured, as outside the game. The tests replace this with a stand-in.
function LibMarkdown.measure_text(text, file, size, flags, scale)
   if not CreateFrame then return nil end
   local measurer = LibMarkdown.measurer
   if not measurer then
      measurer = CreateFrame("Frame")
      measurer:Hide()
      measurer.text = measurer:CreateFontString()
      LibMarkdown.measurer = measurer
   end
   local font = file .. "\0" .. size .. "\0" .. flags .. "\0" .. scale
   if measurer.font ~= font then
      measurer.font = nil
      measurer:SetScale(scale)
      if measurer.text:SetFont(file, size, flags) == false then return nil end
      measurer.font = font
   end
   measurer.text:SetText(text)
   return measurer.text:GetUnboundedStringWidth()
end

-- returns a rendered cell as the text the game draws, for measuring; nil if it has a line break
-- or a block, such as an image, which a row of columns can't hold
function LibMarkdown.drawn_text(self, html)
   local s = self:unescape_special_chars(html)
   if s:find("[&{]") then s = self:entities(s) end
   s = self.escape_naked_angles(s)
   for name in s:gmatch("</?(%a%w*)") do
      name = name:lower()
      if name == "br" or LibMarkdown.flow_blocks[name] or LibMarkdown.void_blocks[name] then return nil end
   end
   if s:gsub("||", ""):find("|n", 1, true) then return nil end
   local format = self.config.table_link_format
   if format then
      s = s:gsub('<a%s[^>]*href="([^"]*)"[^>]*>(.-)</a>', function(href, text)
         local ok, link = pcall(string.format, format, href, text)
         return ok and link or nil
      end)
   end
   s = s:gsub("<[^<>]*>", ""):gsub("&lt;", "<"):gsub("&gt;", ">"):gsub("&quot;", '"'):gsub("&amp;", "&")
   return s
end

-- returns the width of drawn text in the table_font, or nil if it can't be measured
function LibMarkdown.table_text_width(self, text)
   local visible = text:gsub("|[cC]%x%x%x%x%x%x%x%x", ""):gsub("|[cC][nN][%w_]+:", ""):gsub("|[rR]", "")
   if not visible:find("%S") then return 0 end
   local file, size, flags = LibMarkdown.resolve_font(self.config.table_font)
   local width = file and self.measure_text(text, file, size, flags, LibMarkdown.table_scale(self.config))
   if width and width > 0 then return width end
   -- the font may not have loaded yet, so this render isn't kept
   self.measure_failed = true
   return nil
end

-- a transparent texture width pixels wide. It's 1 high, since a height of 0 (the text's) would
-- make the width a multiple of the height.
local function table_spacer(width)
   if width < 1 then return "" end
   return "|TInterface\\Store\\ServicesAtlas:1:" .. width .. ":0:0:1024:1024:1023:1024:1023:1024|t"
end

-- returns a table's rows (lists of rendered cells, the header's first) as lines with aligned
-- columns, or nil if they can't be measured or don't fit
function LibMarkdown.table_grid(self, rows, aligns)
   local config = self.config
   if not LibMarkdown.resolve_font(config.table_font) or self.quote_in_list then return nil end

   local widths, columns = {}, {}
   for r, cells in ipairs(rows) do
      widths[r] = {}
      for c = 1, #aligns do
         local drawn = self:drawn_text(cells[c])
         local width = drawn and self:table_text_width(drawn)
         if not width then return nil end
         widths[r][c] = width
         columns[c] = math.max(columns[c] or 0, math.ceil(width))
      end
   end

   local gap = config.table_gap or 0
   local total = gap * (#columns - 1)
   for _, width in ipairs(columns) do total = total + width end

   -- in a list item, each row starts under the item's text
   local indent = string.rep(config.list_indent, self.list_depth or 0)
   if config.table_width then
      local outer = self:table_text_width(string.rep(config.blockquote_bar, self.quote_depth or 0) .. indent)
      if not outer or total + outer > config.table_width then return nil end
   end

   local lines = {}
   for r, cells in ipairs(rows) do
      -- at is where the row's text has got to. Each spacer is rounded from there, so the
      -- rounding doesn't add up along the row.
      local out, at, left = {}, 0, 0
      local function pad_to(x)
         local width = math.floor(x - at + 0.5)
         if width >= 1 then
            out[#out + 1] = table_spacer(width)
            at = at + width
         end
      end
      for c, column in ipairs(columns) do
         local spare = column - widths[r][c]
         if widths[r][c] > 0 then
            pad_to(left + ((aligns[c] == "right" and spare) or (aligns[c] == "center" and spare / 2) or 0))
         end
         out[#out + 1] = cells[c]
         at, left = at + widths[r][c], left + column + gap
      end
      -- rows of one width stay aligned if the frame centers its text
      pad_to(total)
      lines[#lines + 1] = config.tr .. indent .. table.concat(out) .. config["/tr"]
      if r == 1 and config.table_rule and total >= 1 then
         lines[#lines + 1] = config.tr .. indent .. "|TInterface\\Buttons\\WHITE8X8:1:" .. math.floor(total + 0.5) ..
                             ":0:0:8:8:0:8:0:8:" .. config.table_rule .. "|t" .. config["/tr"]
      end
   end
   return lines
end

-- find GFM tables (a header row, a delimiter row, then rows up to a blank line) and convert
-- them to raw html: with aligned columns if it can measure them (table_grid), or else each row a
-- line of cells between separators. The header row is colored.
function LibMarkdown.tables(self, lines)
   local i = 1
   while i < #lines do
      local aligns = lines[i].type == "normal" and lines[i].line:find("|", 1, true) and
                     lines[i+1].type ~= "indented" and LibMarkdown.table_alignments(lines[i+1].line)
      local head = aligns and LibMarkdown.split_table_row(lines[i].line)
      if head and #head == #aligns then
         local stop = i + 1
         while lines[stop+1] and lines[stop+1].type == "normal" do stop = stop + 1 end

         local function row(cells, open, close)
            local out = {}
            for c = 1, #head do
               out[c] = self.config[open] .. self:span_transform(cells[c] or "") .. self.config[close]
            end
            return out
         end

         local rows = { row(head, "th", "/th") }
         for r = i + 2, stop do
            table.insert(rows, row(LibMarkdown.split_table_row(lines[r].line), "td", "/td"))
         end

         -- a table that starts a list item has the item's marker on its first line
         local after_marker = (self.list_depth or 0) > 0
         for k = 1, i - 1 do after_marker = after_marker and lines[k].type == "blank" end

         local text
         local grid = not after_marker and self:table_grid(rows, aligns)
         if grid then
            -- SimpleHTML shows a newline as a space, which would shift a row, so there are none
            -- in the grid, and the mark takes out any that end up before it
            self.grid_mark = self.grid_mark or self:hash_func("\0grid")
            text = self.config.table .. self.grid_mark .. table.concat(grid) .. self.config["/table"]
         else
            for r, cells in ipairs(rows) do
               rows[r] = self.config.tr .. table.concat(cells, self.config.table_sep) .. self.config["/tr"]
            end
            local align = aligns[1]
            for c = 2, #aligns do if aligns[c] ~= align then align = false end end
            local open = self.config.table
            if align then open = open:gsub("^<p>", '<p align="' .. align .. '">') end
            text = open .. "\n" .. table.concat(rows, "\n") .. "\n" .. self.config["/table"]
         end
         lines = LibMarkdown.splice(lines, i, stop, { { line = text, type = "raw", html = text } })
      end
      i = i + 1
   end
   return lines
end

-- find definition lists, a term line followed by one or more ": definition" lines, and convert
-- each to raw html: the term in its own color, then each definition indented on its own line.
-- Terms and definitions that follow without a blank line between are part of the same list.
function LibMarkdown.definitions(self, lines)
   local i = 1
   while i < #lines do
      if lines[i].type == "normal" and lines[i+1].type == "definition" then
         local stop, parts = i, {}
         while lines[stop] and lines[stop].type == "normal" and lines[stop+1] and lines[stop+1].type == "definition" do
            table.insert(parts, self.config.dt .. self:span_transform(lines[stop].line) .. self.config["/dt"])
            stop = stop + 1
            while lines[stop] and lines[stop].type == "definition" do
               table.insert(parts, self.config.dd .. self:span_transform(lines[stop].text) .. self.config["/dd"])
               stop = stop + 1
            end
         end
         local text = self.config.dl .. table.concat(parts, "\n") .. self.config["/dl"]
         lines = LibMarkdown.splice(lines, i, stop - 1, { { line = text, type = "raw", html = text } })
      end
      i = i + 1
   end
   return lines
end

-- perform all the block level transforms
function LibMarkdown.block_transform(self, text, sublist)
   local lines = LibMarkdown.split(text)
   lines = self:classify_lines(lines)
   lines = self:tables(lines)
   lines = self:headers(lines)
   lines = self:lists(lines, sublist)
   lines = self:codeblocks(lines)
   lines = self:blockquotes(lines)
   lines = self:definitions(lines)
   lines = self:blocks_to_html(lines)

   local text = table.concat(lines, "\n")

   return text
end

-- puts the text just before each <img> (back to the line's start or a tag) in a paragraph of
-- its own. It looks back from each <img>: gsub("([^<>\n]+)(<img") would try every position in
-- the text, which is slow on a long document.
function LibMarkdown.paragraph_before_images(text)
   local out, pos, search = {}, 1, 1
   while true do
      local img = text:find("<img", search, true)
      if not img then break end
      local k = img - 1
      while k >= pos do
         local c = text:byte(k)
         if c == 60 or c == 62 or c == 10 then break end -- < > \n
         k = k - 1
      end
      table.insert(out, text:sub(pos, k))
      if k + 1 <= img - 1 then table.insert(out, "<p>" .. text:sub(k + 1, img - 1) .. "</p>\n") end
      pos, search = img, img + 4
   end
   table.insert(out, text:sub(pos))
   return table.concat(out)
end

function LibMarkdown.last_minute_lmd_fixes(text) --
   text = LibMarkdown.paragraph_before_images(text)
   text = text:gsub("(<img[^>]*>)([^<>]+)","%1<p>%2</p>")
   text = text:gsub("<p>(<img[^>]*>)</p>", "%1")
   text = text:gsub("<p([^>]*)>%s*<p>(.-)</p>%s*</p>", "<p%1>%2</p>")
   text = text:gsub("<p[^>]*>%s*</p>", "")
   -- a block that reopens after a rule or image would start with an empty line
   text = text:gsub("(<p[^>]*>)%s*<br />", "%1")
   local n
   repeat text, n = text:gsub("<br />%s*<br />", "<br />") until n == 0

   return text
end

LibMarkdown.flow_blocks = { p = true, h1 = true, h2 = true, h3 = true }
LibMarkdown.void_blocks = { img = true, hr = true }

-- SimpleHTML lays out a flat run of blocks: <p> and <h1>-<h3> can't hold another block,
-- and <img> and <hr> can't sit inside one. Loose lists, code in list items, and headings
-- in blockquotes nest them, so flatten the html:
--   * a <p> opened inside a block that already has text merges into it, and its close
--     becomes a line break, so a loose list item stays on its marker's line;
--   * any other nested block closes the open one, and the open one reopens after it.
-- A block close that doesn't match the open block is dropped, and blocks still open at the
-- end are closed, since SimpleHTML shows a whole document as raw text if it's malformed.
-- Inline tags (<a>, or ones SimpleHTML ignores, like <b>) get the same care: a close with no
-- open tag is dropped, and tags still open when their block ends are closed with it.
-- <br>, <img>, and <hr> are written self-closed.
function LibMarkdown.flatten_blocks(text)
   local out, stack, pos, memo = {}, {}, 1, {}
   local root_inlines = {} -- inline tags open outside any block

   -- the innermost block whose tags are actually in the output
   local function enclosing()
      for i = #stack, 1, -1 do
         if not stack[i].merged then return stack[i] end
      end
   end

   local function inlines()
      local block = enclosing()
      return block and block.inlines or root_inlines
   end

   local function close_inlines(list)
      for i = #list, 1, -1 do table.insert(out, "</" .. list[i] .. ">") end
      for i = #list, 1, -1 do list[i] = nil end
   end

   local function close_block(block)
      close_inlines(block.inlines)
      table.insert(out, "</" .. block.name .. ">")
   end

   local function reopen(block)
      if block then
         table.insert(out, block.open)
         block.has_text = false
      end
   end

   local void_inlines = { br = true, img = true, hr = true }

   while pos <= #text do
      local lt = text:find("<", pos, true)
      local chunk = text:sub(pos, (lt or #text + 1) - 1)
      if chunk ~= "" then
         table.insert(out, chunk)
         local block = enclosing()
         if block and chunk:find("%S") then block.has_text = true end
      end
      if not lt then break end

      local stop = LibMarkdown.tag_end(text, lt, memo) or lt
      local tag = text:sub(lt, stop)
      local closing, name = tag:match("^<(/?)(%a%w*)")
      local key = name and name:lower()
      local block = enclosing()
      pos = stop + 1

      if key and void_inlines[key] and closing == "" and not tag:find("/>$") then
         tag = tag:sub(1, -2):gsub("%s*$", "") .. " />"
      end

      if key and LibMarkdown.flow_blocks[key] and closing == "" and not tag:find("/>$") then
         if block and key == "p" and block.has_text then
            table.insert(stack, { name = name, merged = true })
         else
            if block then close_block(block) end
            table.insert(out, tag)
            table.insert(stack, { name = name, open = tag, has_text = false, inlines = {} })
         end
      elseif key and LibMarkdown.flow_blocks[key] and closing == "/" then
         if #stack > 0 and stack[#stack].name:lower() == key then
            local top = table.remove(stack)
            if top.merged then
               table.insert(out, "<br />")
            else
               close_block(top)
               reopen(enclosing())
            end
         end
      elseif key and LibMarkdown.void_blocks[key] and closing == "" and block then
         close_block(block)
         table.insert(out, tag)
         reopen(block)
      elseif key and void_inlines[key] and closing == "/" then
         -- </br>, </img>, </hr>: the tag was already closed
      elseif key and closing == "/" then
         -- an inline close: closes the matching open tag and any opened after it, or is dropped
         local list = inlines()
         for i = #list, 1, -1 do
            if list[i]:lower() == key then
               for j = #list, i, -1 do table.insert(out, "</" .. list[j] .. ">") list[j] = nil end
               break
            end
         end
      else
         if key and not void_inlines[key] and not tag:find("/>$") and closing == "" then
            table.insert(inlines(), name)
         end
         table.insert(out, tag)
         if block and key and key ~= "br" then block.has_text = true end
      end
   end
   local block = enclosing()
   if block then close_block(block) end
   close_inlines(root_inlines)
   return table.concat(out)
end

----------------------------------------------------------------------
-- span transform
----------------------------------------------------------------------

-- functions for transforming the text at the span level.

-- these characters may need to be escaped because they have a special
-- meaning in markdown.
LibMarkdown.escape_chars = "'\\`*_{}[]()>#+-.!~^=:'"
LibMarkdown.escape_table = {}

function LibMarkdown.init_escape_table(self)
   self.escape_table = {}
   -- for the emphasis rules: what each hash counts as, seen from before it and from after it
   -- (true for punctuation on both sides)
   self.escape_edges = {}
   -- hashes for a text that's already escaped with other edges, by text and edges
   self.escape_variants = {}
   -- the text each hash stands for
   self.escape_originals = {}
   -- the hashes that stand for an <img>
   self.image_hashes = {}
   for i = 1,#self.escape_chars do
      local c = self.escape_chars:sub(i,i)
      self.escape_table[c] = self:hash_func(c)
      self.escape_edges[self.escape_table[c]] = true
      self.escape_originals[self.escape_table[c]] = c
   end
end

-- adds a new escape to the escape table. To the emphasis rules it counts as punctuation, which
-- starts and ends nearly everything that's escaped (`code`, [links], :shortcodes:), unless source
-- is given: then as source's first and last characters do. Or class says what it counts as:
-- "space", "punct", or "skip" for something with no width, such as a color code, which the rules
-- look past. The same text escaped with different edges gets a hash for each, so what a url
-- counts as doesn't depend on how it was first written in the document.
function LibMarkdown.add_escape(self, text, source, class)
   local edges = true
   if class then
      edges = class
   elseif source and source ~= "" then
      edges = { LibMarkdown.char_class(source, 1) or false, LibMarkdown.char_class_before(source, #source) or false }
   end
   if edges == true then
      if not self.escape_table[text] then
         local hash = self:hash_func(text)
         self.escape_table[text] = hash
         self.escape_originals[hash] = text
         self.escape_edges[hash] = true
         if text:find("^<img") then self.image_hashes[hash] = true end
      end
      return self.escape_table[text]
   end
   local key = text .. "\0" .. (class or (tostring(edges[1]) .. "," .. tostring(edges[2])))
   local hash = self.escape_variants[key]
   if not hash then
      hash = self:hash_func(key)
      self.escape_variants[key] = hash
      self.escape_originals[hash] = text
      self.escape_edges[hash] = edges
   end
   return hash
end

-- A | the library doubled is a hash until the end, so a url can have it back as it was typed.
function LibMarkdown.typed_pipes(self, s)
   local hash = self.escape_table["||"]
   if hash and s then s = s:gsub(hash, "|") end
   return s
end

-- A | starts a UI escape sequence, so one that doesn't start a sequence the game knows is
-- written as ||, which shows one |: otherwise it would join whatever follows it, such as the
-- color of emphasized text, into a broken sequence. \| is a | too. The sequences kept are colors
-- (|cAARRGGBB, |cnNAME:, |r), |n, the grammar forms |1 to |7, and these with data and an end, on
-- one line: |T...|t, |A...|a, |H...|h (and the |h after the link's text), |K...|k, and |W...|w.
-- A sequence that's kept becomes a hash, so nothing in it is read as Markdown: not the _ in a
-- texture's path, nor the :x: in |A:x:0:0|a. The grammar forms that end with a ; are kept up to
-- it (|1A;B; |4one:many; |7one:many;), as is the ^ of |5^. The list is the one at
-- https://warcraft.wiki.gg/wiki/UI_escape_sequences and https://warcraft.wiki.gg/wiki/Hyperlinks.
-- To the emphasis rules a color code or |r isn't there (**|cffff0000red|r** is strong, after a
-- letter too), |n is whitespace, and the others are punctuation.
LibMarkdown.ui_escape_ends = { T = "|t", A = "|a", H = "|h", K = "|k", W = "|w" }
LibMarkdown.ui_escape_patterns = { "^|[cC]%x%x%x%x%x%x%x%x", "^|[cC][nN][%w_]+:",
   "^|[47][^;|\n]*;", "^|1[^;|\n]*;[^;|\n]*;", "^|5%^", "^|[rRnNh1-7]" }

function LibMarkdown.guard_ui_escapes(self, t)
   if not t:find("|", 1, true) then return t end
   -- where s next is at or after from; each search starts where the last one for s ended, so
   -- text with many sequences that never end is still read once
   local known = {}
   local hash_pattern = "^" .. self.hash.identifier .. "%d+x"
   local function next_at(s, from)
      local at = known[s]
      if at == false then return nil end
      if not at or at < from then
         at = from - 1
         -- the |h that starts a hash (|hash12x, a | before an escaped character) isn't an end
         repeat at = t:find(s, at + 1, true) until not at or s ~= "|h" or not t:find(hash_pattern, at + 1)
         known[s] = at or false
      end
      return at or nil
   end

   local out, pos = {}, 1
   while true do
      local bar = t:find("|", pos, true)
      if not bar then break end
      local before = t:sub(pos, bar - 1)
      local following = t:sub(bar + 1, bar + 1)
      local close = LibMarkdown.ui_escape_ends[following]
      local _, stop
      if before:sub(-1) == "\\" then
         -- \| (a \\ is a hash by now, so this backslash isn't escaped itself)
         before, stop = before:sub(1, -2), nil
         table.insert(out, before)
         table.insert(out, self:add_escape("||"))
         pos = bar + 1
      else
         table.insert(out, before)
         if following == "|" then
            table.insert(out, "||")
            pos = bar + 2
         elseif t:find(hash_pattern, bar + 1) then
            -- a | before a code span or an escaped character, whose hash starts with a letter
         elseif close then
            stop = next_at(close, bar + 2)
            local newline = stop and next_at("\n", bar)
            if newline and newline < stop then stop = nil else stop = stop and stop + 1 end
         else
            for _, pattern in ipairs(LibMarkdown.ui_escape_patterns) do
               _, stop = t:find(pattern, bar)
               if stop then break end
            end
         end
         if stop then
            local kind = following:lower()
            local class = ((kind == "c" or kind == "r") and "skip") or (kind == "n" and "space") or nil
            table.insert(out, self:add_escape(t:sub(bar, stop), nil, class))
            pos = stop + 1
         elseif following ~= "|" then
            table.insert(out, self:add_escape("||"))
            pos = bar + 1
         end
      end
   end
   table.insert(out, t:sub(pos))
   return table.concat(out)
end

-- encode backspace-escaped characters in the markdown source.
function LibMarkdown.encode_backslash_escapes(self, t)
   for i=1, self.escape_chars:len() do
      local c = self.escape_chars:sub(i,i)
      t = t:gsub("\\%" .. c, self.escape_table[c])
   end
   return t
end

-- true if tag, a token of tokenize_html, is an <autolink>
function LibMarkdown.is_autolink(tag)
   return tag:find("^<https?:[^'\">%s]+>$") or tag:find("^<ftp:[^'\">%s]+>$") or
          tag:find("^<mailto:[^'\">%s]+>$") or tag:find("^<[-.%w]+%@[-.%w]+>$")
end

-- escape characters that should not be disturbed by markdown.
function LibMarkdown.escape_special_chars(self, text)
   local tokens = LibMarkdown.tokenize_html(text)

   local out = {}
   for _, token in ipairs(tokens) do
      local t = token.text
      if token.type == "tag" then
         -- <y | z> isn't a tag SimpleHTML can read or a link, so it's shown as text, with its |
         local shown = not LibMarkdown.tag_end(t, 1) and not LibMarkdown.is_autolink(t)
         -- in tags, encode * and _ so they don't conflict with their use in markdown.
         t = t:gsub("%*", self.escape_table["*"])
         t = t:gsub("%_", self.escape_table["_"])
         if shown then t = self:guard_ui_escapes(t) end
      else
         t = self:encode_backslash_escapes(self:guard_ui_escapes(t))
      end
      out[#out + 1] = t
   end
   return table.concat(out)
end

-- unescape characters that have been encoded.
-- Every escape is a hash, the hash identifier followed by digits and an x, so one pass finds
-- them all and looks each up (rather than one pass over the text per escape). An escape can hold
-- others, so passes repeat until the text stops changing. Hashes that aren't escapes are kept.
function LibMarkdown.unescape_special_chars(self, t)
   local originals = self.escape_originals
   local pattern = self.hash.identifier .. "%d+x"
   while true do
      local before = t
      t = t:gsub(pattern, originals)
      if t == before then return t end
   end
end

-- encode/escape certain characters inside markdown code runs.
-- the point is that in code, these characters are literals,
-- and lose their special markdown meanings.
function LibMarkdown.encode_code(self, s)
   if s ~= nil then
      s = s:gsub("%&", "&amp;")
      s = s:gsub("<", "&lt;")
      s = s:gsub(">", "&gt;")
      -- | starts a WoW escape sequence (|c, |T, ...); || shows one | instead
      s = s:gsub("|", "||")
      -- for k,v in pairs(self.escape_table) do
      --    s = s:gsub("%"..k, v)
      -- end
   end
   return s or ""
end

-- handle backtick blocks.
function LibMarkdown.code_spans(self, s)
   s = s:gsub("\\\\", self.escape_table["\\"])
   s = s:gsub("\\`", self.escape_table["`"])

   local out, pos, copied = {}, 1, 1
   while true do
      local start, stop = s:find("`+", pos)
      if not start then break end
      local count = stop - start + 1
      -- find a matching numbert of backticks
      local estart, estop = s:find(string.rep("`", count), stop+1)
      local brstart = s:find("\n", stop+1)
      if estart and (not brstart or estart < brstart) then
         local code = s:sub(stop+1, estart-1)
         code = code:gsub("^[ \t]+", "")
         code = code:gsub("[ \t]+$", "")
         code = code:gsub(self.escape_table["\\"], self.escape_table["\\"] .. self.escape_table["\\"])
         code = code:gsub(self.escape_table["`"], self.escape_table["\\"] .. self.escape_table["`"])
         code = self.config.code .. self:encode_code(code) .. self.config["/code"]
         out[#out + 1] = s:sub(copied, start - 1)
         out[#out + 1] = self:add_escape(code)
         pos, copied = estop + 1, estop + 1
      else
         pos = stop + 1
      end
   end
   if copied == 1 then return s end
   out[#out + 1] = s:sub(copied)
   return table.concat(out)
end

-- encode alt text... enodes &, and ".
function LibMarkdown.encode_alt(self, s)
   if not s then return s end
   s = s:gsub('&', '&amp;')
   s = s:gsub('"', '&quot;')
   s = s:gsub('<', '&lt;')
   return s
end

-- forward declaration for link_db as returned by strip_link_definitions.
LibMarkdown.link_database = {}

-- handle image references
-- the url and title in a link's "(url "title")". The url can hold balanced parentheses, as
-- in (https://en.wikipedia.org/wiki/Lua_(programming_language)), or be written as <url>.
function LibMarkdown.link_destination(link)
   local inner = link:sub(2, -2):match("^%s*(.-)%s*$")
   local url, title = inner:match("^<(.-)>%s*[\"'](.*)[\"']$")
   if not url then url, title = inner:match("^(%S+)%s+[\"'](.*)[\"']$") end
   if not url then url = inner:match("^<(.-)>$") or inner end
   return url, title
end

-- an atlas image, ![](atlas:name) or ![](atlas:name 16x16), is shown in the line as a |A escape:
-- SimpleHTML's <img> only takes texture files. Without a size, it's as tall as the text.
LibMarkdown.unknown_icon = "Interface\\ICONS\\INV_Misc_QuestionMark"

-- the icon (a file id or texture path) of a spell, item, currency, or achievement, using the
-- client's API; the question mark icon if there isn't one, or outside the game
function LibMarkdown.game_icon(kind, id)
   id = tonumber(id)
   local ok, icon = pcall(function()
      if kind == "spell" then
         if C_Spell and C_Spell.GetSpellTexture then return C_Spell.GetSpellTexture(id) end
         return GetSpellTexture and GetSpellTexture(id)
      elseif kind == "item" then
         if C_Item and C_Item.GetItemIconByID then return C_Item.GetItemIconByID(id) end
         return GetItemIcon and GetItemIcon(id)
      elseif kind == "currency" then
         local info = C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo and C_CurrencyInfo.GetCurrencyInfo(id)
         return info and info.iconFileID
      elseif kind == "achievement" then
         return GetAchievementInfo and select(10, GetAchievementInfo(id))
      end
   end)
   return ok and icon or LibMarkdown.unknown_icon
end

-- An image that is shown inside the line instead of as a block of its own (SimpleHTML's <img> is
-- always a block), or nil for one that isn't:
--   ![](atlas:name 16x16)            an atlas, as |A
--   ![](spell:133 16x16)             the icon of a spell, item, currency, or achievement, as |T
--   ![](Interface\ICONS\X 16x16 inline)  a texture, marked inline, as |T
-- Without a size, it's as tall as the text.
function LibMarkdown.inline_image(self, url, width, height, inline)
   if not url then return nil end
   local w, h = width or 0, height or 0
   local atlas = url:match("^atlas:(.+)$")
   if atlas then return self:add_escape("|A:" .. atlas .. ":" .. h .. ":" .. w .. "|a") end
   local kind, id = url:match("^(%a+):(%d+)$")
   if kind and LibMarkdown.game_link_types[kind] then
      return self:add_escape("|T" .. LibMarkdown.game_icon(kind, id) .. ":" .. h .. ":" .. w .. "|t")
   end
   if inline then return self:add_escape("|T" .. url .. ":" .. h .. ":" .. w .. "|t") end
end

function LibMarkdown.images(self, text)
   local function image(label, id)
      id = (id or ""):lower()
      if id == "" then id = label:lower() end
      local link = self.link_database[id]
      if not (link and link.url) then return nil end
      local inline = self:inline_image(link.url)
      if inline then return inline end
      -- lmd: simplehtml doesn't support alt text or titles
      return self:add_escape('<img src="' .. self:encode_alt(link.url) ..  '" />')
   end

   -- ![alt][id], and ![alt][] for ![alt][alt]
   local function reference_link(alt, id)
      return image(alt:sub(2, -2), id:sub(2, -2))
   end

   -- ![alt] for ![alt][alt]
   local function shortcut_link(alt)
      return image(alt:sub(2, -2))
   end

   -- ![alt](path "caption" 64x64 right): the path is the first word, and the caption, size,
   -- and alignment can come in any order after it
   local function inline_link(alt, link)
      local inner = link:sub(2, -2):match("^%s*(.-)%s*$")
      local url = self:typed_pipes(inner:match("^<(.-)>") or inner:match("^(%S+)"))
      local title = inner:match('%s"(.-)"') or inner:match("%s'(.-)'")
      local width, height = link:match(' (%d+)[x,./: -]+(%d+)')
      local inline = self:inline_image(url, width, height, (" " .. inner .. " "):find("%sinline%s"))
      if inline then return inline end
      url = self:encode_alt(url)

      local attrs = {}
      title = self:encode_alt(title)

      attrs.src   = url or nil
      attrs.align = link:match(" (left)") or link:match(" (right)") or link:match(" (center)") or nil
      attrs.width, attrs.height = link:match(' (%d+)[x,./: -]+(%d+)')
      attrs.alt    = nil -- alt or nil

      title = title and ('<p' .. (attrs.align and ' align="' .. attrs.align .. '">' or ">") .. 
              self.config.figcaption .. title .. self.config["/figcaption"] .. '</p>\n') or ""

      local tag = "<img"

      for _, k in ipairs({ "src", "width", "height", "align" }) do
         if attrs[k] then tag = tag .. ' ' .. k .. '="' .. attrs[k] .. '"' end
      end

      tag = tag .. ' />'

      return self:add_escape(tag) .. title
   end

   text = text:gsub("!(%b[])[ \t]*\n?[ \t]*(%b[])", reference_link)
   text = text:gsub("!(%b[])(%b())", inline_link)
   text = text:gsub("!(%b[])", shortcut_link)

   return text
end

-- a link's text can show a url without it becoming a second, nested link
function LibMarkdown.guard_link_text(self, text)
   return (text:gsub("://", self:add_escape("://")):gsub("www%.", self:add_escape("www.", "www.")))
end

-- handle anchor references
function LibMarkdown.anchors(self, text)
   -- lmd: simplehtml doesn't support title attributes
   local function anchor(url, label)
      -- emphasis in the link's text is matched here, between the [ and ], and any * or _ left
      -- over is literal, so emphasis can't start outside a link and end inside it. The config
      -- strings go in as hashes: the passes still to come would read them as markup.
      label = self:emphasis_spans(label, "punct", true):gsub("[%*_]", self.escape_table)
      return self:add_escape("<a href=\"" .. self:encode_alt(url) .. "\">") ..
             self:guard_link_text(label) .. self:add_escape("</a>")
   end

   local function lookup(label, id)
      id = (id or ""):lower()
      if id == "" then id = label:lower() end
      local link = self.link_database[id]
      if link and link.url then return anchor(link.url, label) end
   end

   -- [text][id], and [text][] for [text][text]
   local function reference_link(label, id)
      return lookup(label:sub(2, -2), id:sub(2, -2))
   end

   -- [text] for [text][text], when text is a defined link
   local function shortcut_link(label)
      return lookup(label:sub(2, -2))
   end

   local function inline_link(label, link)
      -- the url is as it was typed, with one | where there was one
      local url = self:typed_pipes((LibMarkdown.link_destination(link)))
      return anchor(url, label:sub(2, -2))
   end

   text = text:gsub("(%b[])[ \t]*\n?[ \t]*(%b[])", reference_link)
   text = text:gsub("(%b[])(%b())", inline_link)
   text = text:gsub("(%b[])", shortcut_link)
   return text
end

-- handle auto links, i.e. <http://www.google.com/>.
function LibMarkdown.auto_links(self, text)
   -- the whole link is protected, so the bare url pass doesn't link its text again
   local function link(s)
      -- the text shown needs || for each |; the url is as it was typed
      return self:add_escape("<a href=\"" .. s .. "\">" .. s:gsub("||?", "||") .. "</a>")
   end
   local function mail(s)
      s = self:unescape_special_chars(s)
      local address = "mailto:" .. s
      return self:add_escape("<a href=\"" .. address .. "\">" .. s .. "</a>")
   end
   -- links
   text = text:gsub("<(https?:[^'\">%s]+)>", link)
   text = text:gsub("<(ftp:[^'\">%s]+)>", link)

   -- mail
   text = text:gsub("<mailto:([^'\">%s]+)>", mail)
   text = text:gsub("<([-.%w]+%@[-.%w]+)>", mail)
   return text
end

-- links bare urls (GFM autolinks): http:// and https:// urls, and www. ones (linked as http://).
-- Trailing punctuation, and a ) that doesn't close a ( in the url, stay outside the link.
-- Urls inside html tags or raw <a> elements are left alone.
LibMarkdown.bare_url_patterns = { "%f[%w]https?://[^%s<>\"']+", "%f[%w]www%.[%w%-][^%s<>\"']*" }

function LibMarkdown.bare_links(self, text)
   local function linkify(s)
      local out, pos = {}, 1
      -- each pattern's next match at or after pos, searched for again only once pos has passed
      -- it: a search for a kind of url that isn't there reads to the end of the text
      local found = {}
      local function next_url()
         local start, stop
         for i, pattern in ipairs(LibMarkdown.bare_url_patterns) do
            local match = found[i]
            if match == nil or (match and match[1] < pos) then
               local a, b = s:find(pattern, pos)
               match = a and { a, b } or false
               found[i] = match
            end
            if match and (not start or match[1] < start) then start, stop = match[1], match[2] end
         end
         return start, stop
      end
      while true do
         local start, stop = next_url()
         if not start then break end
         local url = s:sub(start, stop)
         while true do
            local trimmed = url:gsub("[%.,:;!%?%*_~'\"]+$", "")
            local _, opens = trimmed:gsub("%(", "")
            local _, closes = trimmed:gsub("%)", "")
            if trimmed:sub(-1) == ")" and closes > opens then trimmed = trimmed:sub(1, -2) end
            if trimmed == url then break end
            url = trimmed
         end
         local href = self:typed_pipes(url:match("^www%.") and ("http://" .. url) or url)
         table.insert(out, s:sub(pos, start - 1))
         table.insert(out, self:add_escape('<a href="' .. href .. '">' .. url .. "</a>", url))
         pos = start + #url
      end
      table.insert(out, s:sub(pos))
      return table.concat(out)
   end

   local out, in_a = {}, false
   for _, token in ipairs(LibMarkdown.tokenize_html(text)) do
      local t = token.text
      if token.type == "tag" then
         local closing, name = t:match("^<(/?)(%a%w*)")
         if name and name:lower() == "a" then in_a = closing == "" end
      elseif not in_a then
         t = linkify(t)
      end
      table.insert(out, t)
   end
   return table.concat(out)
end

-- returns the position of the ">" that ends the tag or comment starting at the "<" at
-- pos, or nil if that "<" doesn't start one SimpleHTML could parse. SimpleHTML shows a
-- whole document as raw text when any of it is malformed, and it needs quoted attributes.
function LibMarkdown.tag_end(s, pos, memo)
   if s:sub(pos, pos + 3) == "<!--" then
      -- memo, a table kept for one pass over s, remembers that no comment ends from here on
      if memo and memo.no_comment_end then return nil end
      local _, stop = s:find("-->", pos + 4, true)
      if memo and not stop then memo.no_comment_end = true end
      return stop
   end
   local _, stop = s:find("^</%a%w*%s*>", pos)
   if stop then return stop end
   _, stop = s:find("^<%a%w*", pos)
   if not stop then return nil end
   local i = stop + 1
   while true do
      local _, close = s:find("^%s*/?>", i)
      if close then return close end
      local _, eq = s:find("^%s+[%a_:][%w_:%.%-]*%s*=%s*", i)
      if not eq then return nil end
      local quote = s:sub(eq + 1, eq + 1)
      if quote ~= '"' and quote ~= "'" then return nil end
      local endquote = s:find(quote, eq + 2, true)
      if not endquote then return nil end
      i = endquote + 1
   end
end

-- encodes every "<" that doesn't start a tag or comment (e.g. "x<y", "<3").
function LibMarkdown.escape_naked_angles(s)
   local out, pos, memo = {}, 1, {}
   while true do
      local lt = s:find("<", pos, true)
      if not lt then break end
      table.insert(out, s:sub(pos, lt - 1))
      local stop = LibMarkdown.tag_end(s, lt, memo)
      if stop then
         table.insert(out, s:sub(lt, stop))
         pos = stop + 1
      else
         table.insert(out, "&lt;")
         pos = lt + 1
      end
   end
   table.insert(out, s:sub(pos))
   return table.concat(out)
end

-- encode free standing amps (&) and angles (<)... note that this does not
-- encode free >.
function LibMarkdown.amps_and_angles(self, s)
   -- encode amps that don't start a &name; &#123; or &#x7B; reference
   local pos = 1
   while true do
      local amp = s:find("&", pos, true)
      if not amp then break end
      if not (s:find("^&%a%w*;", amp) or s:find("^&#%d+;", amp) or s:find("^&#[xX]%x+;", amp)) then
         s = s:sub(1, amp - 1) .. "&amp;" .. s:sub(amp + 1)
      end
      pos = amp + 1
   end

   -- encode naked <'s
   s = LibMarkdown.escape_naked_angles(s)

   -- what about >, nothing done in the original markdown source to handle them
   return s
end

-- the Unicode superscript and subscript forms of the characters that have one
LibMarkdown.superscripts = {
   ["0"] = "⁰", ["1"] = "¹", ["2"] = "²", ["3"] = "³", ["4"] = "⁴", ["5"] = "⁵", ["6"] = "⁶", ["7"] = "⁷",
   ["8"] = "⁸", ["9"] = "⁹", ["+"] = "⁺", ["-"] = "⁻", ["="] = "⁼", ["("] = "⁽", [")"] = "⁾", n = "ⁿ", i = "ⁱ",
}
LibMarkdown.subscripts = {
   ["0"] = "₀", ["1"] = "₁", ["2"] = "₂", ["3"] = "₃", ["4"] = "₄", ["5"] = "₅", ["6"] = "₆", ["7"] = "₇",
   ["8"] = "₈", ["9"] = "₉", ["+"] = "₊", ["-"] = "₋", ["="] = "₌", ["("] = "₍", [")"] = "₎",
}

-- replaces each :name: that has a config[":name:"] entry with it, such as :check: or :gold:
function LibMarkdown.shortcodes(self, text)
   return (text:gsub(":([%w_%+%-]+):", function(name)
      local icon = self.config[":" .. name .. ":"]
      if icon then return self:add_escape(icon) end
   end))
end

-- Emphasis follows CommonMark's rules (spec 6.2, and "process emphasis" in its appendix A): runs
-- of * and _ are classified by the characters around them, then closers are matched to openers.

-- "space" or "punct" for each ASCII whitespace and punctuation character, by byte
LibMarkdown.ascii_class = {}
for b = 9, 13 do LibMarkdown.ascii_class[b] = "space" end
LibMarkdown.ascii_class[32] = "space"
for _, range in ipairs({ { 33, 47 }, { 58, 64 }, { 91, 96 }, { 123, 126 } }) do
   for b = range[1], range[2] do LibMarkdown.ascii_class[b] = "punct" end
end

-- Unicode whitespace (the Zs category), as first and last code points
LibMarkdown.unicode_spaces = { 0xA0,0xA0, 0x1680,0x1680, 0x2000,0x200A, 0x202F,0x202F, 0x205F,0x205F, 0x3000,0x3000 }

-- Unicode punctuation and symbols (the P and S categories of Unicode 15.0.0) above ASCII, as first
-- and last code points in ascending order. Generated from Python's unicodedata; tests/run_tests.py
-- compares it with that.
LibMarkdown.unicode_version = "15.0.0"
LibMarkdown.unicode_punctuation = {
   0xA1,0xA9, 0xAB,0xAC, 0xAE,0xB1, 0xB4,0xB4, 0xB6,0xB8, 0xBB,0xBB, 0xBF,0xBF, 0xD7,0xD7, 0xF7,0xF7,
   0x2C2,0x2C5, 0x2D2,0x2DF, 0x2E5,0x2EB, 0x2ED,0x2ED, 0x2EF,0x2FF, 0x375,0x375, 0x37E,0x37E, 0x384,0x385,
   0x387,0x387, 0x3F6,0x3F6, 0x482,0x482, 0x55A,0x55F, 0x589,0x58A, 0x58D,0x58F, 0x5BE,0x5BE, 0x5C0,0x5C0,
   0x5C3,0x5C3, 0x5C6,0x5C6, 0x5F3,0x5F4, 0x606,0x60F, 0x61B,0x61B, 0x61D,0x61F, 0x66A,0x66D, 0x6D4,0x6D4,
   0x6DE,0x6DE, 0x6E9,0x6E9, 0x6FD,0x6FE, 0x700,0x70D, 0x7F6,0x7F9, 0x7FE,0x7FF, 0x830,0x83E, 0x85E,0x85E,
   0x888,0x888, 0x964,0x965, 0x970,0x970, 0x9F2,0x9F3, 0x9FA,0x9FB, 0x9FD,0x9FD, 0xA76,0xA76, 0xAF0,0xAF1,
   0xB70,0xB70, 0xBF3,0xBFA, 0xC77,0xC77, 0xC7F,0xC7F, 0xC84,0xC84, 0xD4F,0xD4F, 0xD79,0xD79, 0xDF4,0xDF4,
   0xE3F,0xE3F, 0xE4F,0xE4F, 0xE5A,0xE5B, 0xF01,0xF17, 0xF1A,0xF1F, 0xF34,0xF34, 0xF36,0xF36, 0xF38,0xF38,
   0xF3A,0xF3D, 0xF85,0xF85, 0xFBE,0xFC5, 0xFC7,0xFCC, 0xFCE,0xFDA, 0x104A,0x104F, 0x109E,0x109F,
   0x10FB,0x10FB, 0x1360,0x1368, 0x1390,0x1399, 0x1400,0x1400, 0x166D,0x166E, 0x169B,0x169C, 0x16EB,0x16ED,
   0x1735,0x1736, 0x17D4,0x17D6, 0x17D8,0x17DB, 0x1800,0x180A, 0x1940,0x1940, 0x1944,0x1945, 0x19DE,0x19FF,
   0x1A1E,0x1A1F, 0x1AA0,0x1AA6, 0x1AA8,0x1AAD, 0x1B5A,0x1B6A, 0x1B74,0x1B7E, 0x1BFC,0x1BFF, 0x1C3B,0x1C3F,
   0x1C7E,0x1C7F, 0x1CC0,0x1CC7, 0x1CD3,0x1CD3, 0x1FBD,0x1FBD, 0x1FBF,0x1FC1, 0x1FCD,0x1FCF, 0x1FDD,0x1FDF,
   0x1FED,0x1FEF, 0x1FFD,0x1FFE, 0x2010,0x2027, 0x2030,0x205E, 0x207A,0x207E, 0x208A,0x208E, 0x20A0,0x20C0,
   0x2100,0x2101, 0x2103,0x2106, 0x2108,0x2109, 0x2114,0x2114, 0x2116,0x2118, 0x211E,0x2123, 0x2125,0x2125,
   0x2127,0x2127, 0x2129,0x2129, 0x212E,0x212E, 0x213A,0x213B, 0x2140,0x2144, 0x214A,0x214D, 0x214F,0x214F,
   0x218A,0x218B, 0x2190,0x2426, 0x2440,0x244A, 0x249C,0x24E9, 0x2500,0x2775, 0x2794,0x2B73, 0x2B76,0x2B95,
   0x2B97,0x2BFF, 0x2CE5,0x2CEA, 0x2CF9,0x2CFC, 0x2CFE,0x2CFF, 0x2D70,0x2D70, 0x2E00,0x2E2E, 0x2E30,0x2E5D,
   0x2E80,0x2E99, 0x2E9B,0x2EF3, 0x2F00,0x2FD5, 0x2FF0,0x2FFB, 0x3001,0x3004, 0x3008,0x3020, 0x3030,0x3030,
   0x3036,0x3037, 0x303D,0x303F, 0x309B,0x309C, 0x30A0,0x30A0, 0x30FB,0x30FB, 0x3190,0x3191, 0x3196,0x319F,
   0x31C0,0x31E3, 0x3200,0x321E, 0x322A,0x3247, 0x3250,0x3250, 0x3260,0x327F, 0x328A,0x32B0, 0x32C0,0x33FF,
   0x4DC0,0x4DFF, 0xA490,0xA4C6, 0xA4FE,0xA4FF, 0xA60D,0xA60F, 0xA673,0xA673, 0xA67E,0xA67E, 0xA6F2,0xA6F7,
   0xA700,0xA716, 0xA720,0xA721, 0xA789,0xA78A, 0xA828,0xA82B, 0xA836,0xA839, 0xA874,0xA877, 0xA8CE,0xA8CF,
   0xA8F8,0xA8FA, 0xA8FC,0xA8FC, 0xA92E,0xA92F, 0xA95F,0xA95F, 0xA9C1,0xA9CD, 0xA9DE,0xA9DF, 0xAA5C,0xAA5F,
   0xAA77,0xAA79, 0xAADE,0xAADF, 0xAAF0,0xAAF1, 0xAB5B,0xAB5B, 0xAB6A,0xAB6B, 0xABEB,0xABEB, 0xFB29,0xFB29,
   0xFBB2,0xFBC2, 0xFD3E,0xFD4F, 0xFDCF,0xFDCF, 0xFDFC,0xFDFF, 0xFE10,0xFE19, 0xFE30,0xFE52, 0xFE54,0xFE66,
   0xFE68,0xFE6B, 0xFF01,0xFF0F, 0xFF1A,0xFF20, 0xFF3B,0xFF40, 0xFF5B,0xFF65, 0xFFE0,0xFFE6, 0xFFE8,0xFFEE,
   0xFFFC,0xFFFD, 0x10100,0x10102, 0x10137,0x1013F, 0x10179,0x10189, 0x1018C,0x1018E, 0x10190,0x1019C,
   0x101A0,0x101A0, 0x101D0,0x101FC, 0x1039F,0x1039F, 0x103D0,0x103D0, 0x1056F,0x1056F, 0x10857,0x10857,
   0x10877,0x10878, 0x1091F,0x1091F, 0x1093F,0x1093F, 0x10A50,0x10A58, 0x10A7F,0x10A7F, 0x10AC8,0x10AC8,
   0x10AF0,0x10AF6, 0x10B39,0x10B3F, 0x10B99,0x10B9C, 0x10EAD,0x10EAD, 0x10F55,0x10F59, 0x10F86,0x10F89,
   0x11047,0x1104D, 0x110BB,0x110BC, 0x110BE,0x110C1, 0x11140,0x11143, 0x11174,0x11175, 0x111C5,0x111C8,
   0x111CD,0x111CD, 0x111DB,0x111DB, 0x111DD,0x111DF, 0x11238,0x1123D, 0x112A9,0x112A9, 0x1144B,0x1144F,
   0x1145A,0x1145B, 0x1145D,0x1145D, 0x114C6,0x114C6, 0x115C1,0x115D7, 0x11641,0x11643, 0x11660,0x1166C,
   0x116B9,0x116B9, 0x1173C,0x1173F, 0x1183B,0x1183B, 0x11944,0x11946, 0x119E2,0x119E2, 0x11A3F,0x11A46,
   0x11A9A,0x11A9C, 0x11A9E,0x11AA2, 0x11B00,0x11B09, 0x11C41,0x11C45, 0x11C70,0x11C71, 0x11EF7,0x11EF8,
   0x11F43,0x11F4F, 0x11FD5,0x11FF1, 0x11FFF,0x11FFF, 0x12470,0x12474, 0x12FF1,0x12FF2, 0x16A6E,0x16A6F,
   0x16AF5,0x16AF5, 0x16B37,0x16B3F, 0x16B44,0x16B45, 0x16E97,0x16E9A, 0x16FE2,0x16FE2, 0x1BC9C,0x1BC9C,
   0x1BC9F,0x1BC9F, 0x1CF50,0x1CFC3, 0x1D000,0x1D0F5, 0x1D100,0x1D126, 0x1D129,0x1D164, 0x1D16A,0x1D16C,
   0x1D183,0x1D184, 0x1D18C,0x1D1A9, 0x1D1AE,0x1D1EA, 0x1D200,0x1D241, 0x1D245,0x1D245, 0x1D300,0x1D356,
   0x1D6C1,0x1D6C1, 0x1D6DB,0x1D6DB, 0x1D6FB,0x1D6FB, 0x1D715,0x1D715, 0x1D735,0x1D735, 0x1D74F,0x1D74F,
   0x1D76F,0x1D76F, 0x1D789,0x1D789, 0x1D7A9,0x1D7A9, 0x1D7C3,0x1D7C3, 0x1D800,0x1D9FF, 0x1DA37,0x1DA3A,
   0x1DA6D,0x1DA74, 0x1DA76,0x1DA83, 0x1DA85,0x1DA8B, 0x1E14F,0x1E14F, 0x1E2FF,0x1E2FF, 0x1E95E,0x1E95F,
   0x1ECAC,0x1ECAC, 0x1ECB0,0x1ECB0, 0x1ED2E,0x1ED2E, 0x1EEF0,0x1EEF1, 0x1F000,0x1F02B, 0x1F030,0x1F093,
   0x1F0A0,0x1F0AE, 0x1F0B1,0x1F0BF, 0x1F0C1,0x1F0CF, 0x1F0D1,0x1F0F5, 0x1F10D,0x1F1AD, 0x1F1E6,0x1F202,
   0x1F210,0x1F23B, 0x1F240,0x1F248, 0x1F250,0x1F251, 0x1F260,0x1F265, 0x1F300,0x1F6D7, 0x1F6DC,0x1F6EC,
   0x1F6F0,0x1F6FC, 0x1F700,0x1F776, 0x1F77B,0x1F7D9, 0x1F7E0,0x1F7EB, 0x1F7F0,0x1F7F0, 0x1F800,0x1F80B,
   0x1F810,0x1F847, 0x1F850,0x1F859, 0x1F860,0x1F887, 0x1F890,0x1F8AD, 0x1F8B0,0x1F8B1, 0x1F900,0x1FA53,
   0x1FA60,0x1FA6D, 0x1FA70,0x1FA7C, 0x1FA80,0x1FA88, 0x1FA90,0x1FABD, 0x1FABF,0x1FAC5, 0x1FACE,0x1FADB,
   0x1FAE0,0x1FAE8, 0x1FAF0,0x1FAF8, 0x1FB00,0x1FB92, 0x1FB94,0x1FBCA,
}

-- true if code point cp is in one of the ranges, a list of first and last code points in order
function LibMarkdown.in_ranges(ranges, cp)
   local low, high = 1, #ranges / 2
   while low <= high do
      local mid = math.floor((low + high) / 2)
      if cp < ranges[2 * mid - 1] then high = mid - 1
      elseif cp > ranges[2 * mid] then low = mid + 1
      else return true end
   end
   return false
end

-- "space", "punct", or nil (any other character) for the character whose first byte is at pos
function LibMarkdown.char_class(text, pos)
   local b = text:byte(pos)
   if not b then return "space" end
   if b < 0x80 then return LibMarkdown.ascii_class[b] end
   local cp, more
   if b >= 0xF0 then cp, more = b - 0xF0, 3
   elseif b >= 0xE0 then cp, more = b - 0xE0, 2
   elseif b >= 0xC0 then cp, more = b - 0xC0, 1
   else return nil end
   for i = 1, more do
      local c = text:byte(pos + i)
      if not c or c < 0x80 or c > 0xBF then return nil end
      cp = cp * 0x40 + (c - 0x80)
   end
   if LibMarkdown.in_ranges(LibMarkdown.unicode_spaces, cp) then return "space" end
   if LibMarkdown.in_ranges(LibMarkdown.unicode_punctuation, cp) then return "punct" end
   return nil
end

-- the same for the character whose last byte is at pos
function LibMarkdown.char_class_before(text, pos)
   local first = pos
   while first > 1 and pos - first < 3 do
      local b = text:byte(first)
      if b < 0x80 or b > 0xBF then break end
      first = first - 1
   end
   return LibMarkdown.char_class(text, first)
end

-- The class of the character that starts at pos (forward), or that ends at pos. Past either end
-- of the text it's edge, or whitespace. A hash counts as the text it replaced did: punctuation
-- for an escaped character, a code span, a link, a footnote reference, or a shortcode, which all
-- start and end with it, and the url's own first and last characters for a bare url. A hash
-- with no width (a color code) is looked past, to the character on its other side.
function LibMarkdown.class_at(self, text, pos, forward, edge)
   local id = self.hash.identifier
   while true do
      if pos < 1 or pos > #text then return edge or "space" end
      local hash
      if forward then
         hash = text:match("^" .. id .. "%d+x", pos)
      elseif text:byte(pos) == 120 then -- x, which ends every hash
         hash = text:sub(math.max(1, pos - 40), pos):match(id .. "%d+x$")
      end
      local edges = hash and self.escape_edges[hash]
      if edges == "skip" then
         pos = forward and pos + #hash or pos - #hash
      elseif edges == true then
         return "punct"
      elseif type(edges) == "string" then
         return edges
      elseif edges then
         return edges[forward and 1 or 2] or nil
      elseif forward then
         return LibMarkdown.char_class(text, pos)
      else
         return LibMarkdown.char_class_before(text, pos)
      end
   end
end

-- raw html tags that have no closing tag
LibMarkdown.void_tags = { br = true, img = true, hr = true }

-- *em*, **strong**, and the _ forms. Each matched pair becomes the em or strong config strings;
-- an em and a strong around the same text, as in ***both*** or **_both_**, become strong_em's.
-- edge is the class of what's around the text: whitespace, or "punct" for a link's text.
-- With protect, the config strings go in as hashes.
function LibMarkdown.emphasis_spans(self, text, edge, protect)
   if not text:find("[%*_]") then return text end

   -- Emphasis can't start inside a raw html element and end outside it, or the reverse: the
   -- color would run across the tag. Each open element is a context, and runs pair within one.
   -- (head starts the list of runs, below; a context's floor is the last run before it)
   local head = { index = 0 }
   local last = head
   local open, contexts = {}, 0
   local function scan_tags(s)
      for closing, name, rest in s:gmatch("<(/?)(%a%w*)([^<>]*)>") do
         name = name:lower()
         if closing == "/" then
            for i = #open, 1, -1 do
               if open[i].name == name then
                  for j = #open, i, -1 do open[j] = nil end
                  break
               end
            end
         elseif not LibMarkdown.void_tags[name] and rest:sub(-1) ~= "/" then
            contexts = contexts + 1
            open[#open + 1] = { name = name, id = contexts, floor = last.index }
         end
      end
   end

   -- split the text into strings and delimiter runs; the runs that can open or close
   -- emphasis form a linked list, the delimiter stack
   local parts = {}
   local pos = 1
   while true do
      local start = text:find("[%*_]", pos)
      if not start then break end
      local char = text:sub(start, start)
      local _, stop = text:find(char == "*" and "^%*+" or "^_+", start)
      local before = self:class_at(text, start - 1, false, edge)
      local after = self:class_at(text, stop + 1, true, edge)
      local left = after ~= "space" and (after ~= "punct" or before ~= nil)
      local right = before ~= "space" and (before ~= "punct" or after ~= nil)
      local run = { char = char, count = stop - start + 1, length = stop - start + 1, opens = {}, closes = {} }
      if char == "*" then
         run.can_open, run.can_close = left, right
      else
         -- _ can't open or close emphasis inside a word
         run.can_open = left and (not right or before == "punct")
         run.can_close = right and (not left or after == "punct")
      end
      if start > pos then
         local s = text:sub(pos, start - 1)
         if s:find("<", 1, true) then scan_tags(s) end
         table.insert(parts, s)
      end
      table.insert(parts, run)
      if run.can_open or run.can_close then
         run.context = open[#open] and open[#open].id or 0
         run.floor = open[#open] and open[#open].floor or 0
         run.index = last.index + 1
         run.prev, last.next = last, run
         last = run
      end
      pos = stop + 1
   end
   if not head.next then return text end
   if pos <= #text then table.insert(parts, text:sub(pos)) end

   local function remove(run)
      run.prev.next = run.next
      if run.next then run.next.prev = run.prev end
   end

   -- Match each closer to the nearest opener before it. bottoms holds, for each kind of
   -- closer, the index of the last run known to have no opener for it at or before it.
   local bottoms = {}
   local closer = head.next
   while closer do
      if not closer.can_close then
         closer = closer.next
      else
         local key = closer.char .. (closer.can_open and "o" or "c") .. (closer.length % 3) .. ":" .. closer.context
         local bottom = math.max(bottoms[key] or 0, closer.floor)
         local opener = closer.prev
         while opener.index > bottom do
            -- a run that can both open and close doesn't pair with one whose length adds up
            -- with its own to a multiple of 3, unless both lengths are multiples of 3
            if opener.can_open and opener.char == closer.char and opener.context == closer.context and not
               ((closer.can_open or opener.can_close) and closer.length % 3 ~= 0
                and (opener.length + closer.length) % 3 == 0) then
               break
            end
            opener = opener.prev
         end
         if opener.index > bottom then
            local used = (opener.count >= 2 and closer.count >= 2) and 2 or 1
            local match = { kind = used == 2 and "strong" or "em" }
            table.insert(opener.opens, match)
            table.insert(closer.closes, match)
            opener.count, closer.count = opener.count - used, closer.count - used
            -- the runs between the two can't match anything now
            opener.next, closer.prev = closer, opener
            if opener.count == 0 then remove(opener) end
            if closer.count == 0 then
               remove(closer)
               closer = closer.next
            end
         else
            bottoms[key] = closer.prev.index
            if not closer.can_open then remove(closer) end
            closer = closer.next
         end
      end
   end

   -- a run is shown as what it closed, then its unmatched characters, then what it opened
   local tokens = {}
   for _, part in ipairs(parts) do
      if type(part) == "string" then
         table.insert(tokens, part)
      else
         for _, match in ipairs(part.closes) do
            table.insert(tokens, { close = match })
            match.closed_at = #tokens
         end
         if part.count > 0 then table.insert(tokens, part.char:rep(part.count)) end
         for i = #part.opens, 1, -1 do table.insert(tokens, { open = part.opens[i] }) end
      end
   end

   -- an em right around a strong, or a strong right around an em, gets strong_em's color,
   -- not one color nested in the other
   for i = 1, #tokens - 1 do
      local outer, inner = tokens[i].open, tokens[i + 1].open
      if outer and inner and not outer.merged and outer.kind ~= "strong_em" and outer.kind ~= inner.kind
         and inner.closed_at + 1 == outer.closed_at then
         outer.kind, inner.merged = "strong_em", true
      end
   end

   local out = {}
   for _, token in ipairs(tokens) do
      if type(token) == "string" then
         table.insert(out, token)
      else
         local match = token.open or token.close
         if not match.merged then
            local s = self.config[(token.open and "" or "/") .. match.kind]
            table.insert(out, protect and self:add_escape(s) or s)
         end
      end
   end
   return table.concat(out)
end

-- handles emphasis markers (* and _) and the other paired markers in the text.
function LibMarkdown.emphasis(self, text)
   -- The other markers are matched first, and their config strings go in as hashes: next to a
   -- * or _ they count as the ~ = or ^ they replaced, and no later pass reads them as markup.
   local function wrap(kind, inner)
      return self:add_escape(self.config[kind]) .. inner .. self:add_escape(self.config["/" .. kind])
   end

   -- ~~strikethrough~~ and ==highlight==; the text inside can't start or end with a space
   text = text:gsub("~~([^%s~].-)~~", function(inner)
      if inner:find("%s$") then return nil end
      return wrap("del", inner)
   end)
   text = text:gsub("==([^%s=].-)==", function(inner)
      if inner:find("%s$") then return nil end
      return wrap("mark", inner)
   end)

   -- ^superscript^ and ~subscript~ (as in Pandoc), without spaces inside
   local function script(kind, glyphs)
      return function(inner)
         -- ASCII ranges, not %w, which can match bytes of UTF-8 characters in some locales
         if self.config.script_glyphs then
            local out = inner:gsub("[0-9A-Za-z%+%-=%(%)]", glyphs)
            -- an empty hash on each side, so the glyphs' ends count as the marker that was there
            if not out:find("[0-9A-Za-z%+%-=%(%)]") then return self:add_escape("") .. out .. self:add_escape("") end
         end
         return wrap(kind, inner)
      end
   end
   text = text:gsub("%^([^%s%^]+)%^", script("sup", LibMarkdown.superscripts))
   text = text:gsub("~([^%s~]+)~", script("sub", LibMarkdown.subscripts))

   return self:emphasis_spans(text)
end

-- SimpleHTML decodes only &amp; &lt; &gt; and &quot;, so other character references are
-- decoded to UTF-8 here. Latin-1 runs from U+00A0 to U+00FF in this order.
LibMarkdown.latin1_entities = {
   "nbsp", "iexcl", "cent", "pound", "curren", "yen", "brvbar", "sect", "uml", "copy", "ordf", "laquo",
   "not", "shy", "reg", "macr", "deg", "plusmn", "sup2", "sup3", "acute", "micro", "para", "middot",
   "cedil", "sup1", "ordm", "raquo", "frac14", "frac12", "frac34", "iquest",
   "Agrave", "Aacute", "Acirc", "Atilde", "Auml", "Aring", "AElig", "Ccedil", "Egrave", "Eacute", "Ecirc", "Euml",
   "Igrave", "Iacute", "Icirc", "Iuml", "ETH", "Ntilde", "Ograve", "Oacute", "Ocirc", "Otilde", "Ouml", "times",
   "Oslash", "Ugrave", "Uacute", "Ucirc", "Uuml", "Yacute", "THORN", "szlig",
   "agrave", "aacute", "acirc", "atilde", "auml", "aring", "aelig", "ccedil", "egrave", "eacute", "ecirc", "euml",
   "igrave", "iacute", "icirc", "iuml", "eth", "ntilde", "ograve", "oacute", "ocirc", "otilde", "ouml", "divide",
   "oslash", "ugrave", "uacute", "ucirc", "uuml", "yacute", "thorn", "yuml",
}

LibMarkdown.named_entities = {
   apos   = 0x0027, OElig  = 0x0152, oelig  = 0x0153, Scaron = 0x0160, scaron = 0x0161, Yuml   = 0x0178,
   fnof   = 0x0192, circ   = 0x02C6, tilde  = 0x02DC, ndash  = 0x2013, mdash  = 0x2014, lsquo  = 0x2018,
   rsquo  = 0x2019, sbquo  = 0x201A, ldquo  = 0x201C, rdquo  = 0x201D, bdquo  = 0x201E, dagger = 0x2020,
   Dagger = 0x2021, bull   = 0x2022, hellip = 0x2026, permil = 0x2030, prime  = 0x2032, Prime  = 0x2033,
   lsaquo = 0x2039, rsaquo = 0x203A, euro   = 0x20AC, trade  = 0x2122, larr   = 0x2190, uarr   = 0x2191,
   rarr   = 0x2192, darr   = 0x2193, harr   = 0x2194, minus  = 0x2212, infin  = 0x221E, ne     = 0x2260,
   le     = 0x2264, ge     = 0x2265, spades = 0x2660, clubs  = 0x2663, hearts = 0x2665, diams  = 0x2666,
}
for i, name in ipairs(LibMarkdown.latin1_entities) do LibMarkdown.named_entities[name] = 0x9F + i end

-- characters that are markup to SimpleHTML or WoW (| starts an escape sequence)
LibMarkdown.entity_markup = { [34] = "&quot;", [38] = "&amp;", [60] = "&lt;", [62] = "&gt;", [124] = "||" }

-- returns the text for code point cp, or nil for one that isn't a valid character.
function LibMarkdown.entity_char(cp)
   if not cp or cp < 1 or cp > 0x10FFFF or (cp >= 0xD800 and cp <= 0xDFFF) then return nil end
   if LibMarkdown.entity_markup[cp] then return LibMarkdown.entity_markup[cp] end
   local floor = math.floor
   if cp < 0x80 then
      return string.char(cp)
   elseif cp < 0x800 then
      return string.char(0xC0 + floor(cp / 0x40), 0x80 + cp % 0x40)
   elseif cp < 0x10000 then
      return string.char(0xE0 + floor(cp / 0x1000), 0x80 + floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
   end
   return string.char(0xF0 + floor(cp / 0x40000), 0x80 + floor(cp / 0x1000) % 0x40,
                      0x80 + floor(cp / 0x40) % 0x40, 0x80 + cp % 0x40)
end

-- entities and raid targeting icons
function LibMarkdown.entities(self, text)
   -- LMD: added this. One pass each, looking the name up, rather than a pass per name.
   local spacing = {}
   for _, k in ipairs(self.entities_list) do spacing[k] = self.config[k] end
   text = text:gsub("&(%w+);", spacing)

   -- {rt1} {RT1} {Star} {star} {STAR}: the raid target icons
   local icons = {}
   for rt, aliases in pairs(self.rt_list) do
      icons[rt], icons[rt:upper()] = self.config[rt], self.config[rt]
      for _, aka in ipairs(aliases) do
         icons[aka], icons[aka:lower()], icons[aka:upper()] = self.config[rt], self.config[rt], self.config[rt]
      end
   end
   text = text:gsub("{(%w+)}", icons)

   text = text:gsub("&#[xX](%x+);", function(hex) return self.entity_char(tonumber(hex, 16)) end)
   text = text:gsub("&#(%d+);", function(dec) return self.entity_char(tonumber(dec)) end)
   text = text:gsub("&(%w+);", function(name)
      local cp = self.named_entities[name]
      return cp and self.entity_char(cp)
   end)

   -- any & left over would be an entity SimpleHTML can't parse, so show it literally
   text = text:gsub("&(%a*;?)", function(rest)
      if rest == "amp;" or rest == "lt;" or rest == "gt;" or rest == "quot;" then return nil end
      return "&amp;" .. rest
   end)

   return text
end

-- handles line break markers in the text.
-- a line ending in two spaces, or in a backslash, breaks there; with hard_breaks, every line does.
-- (Those breaks keep no newline: SimpleHTML would show it as a space starting the next line.)
function LibMarkdown.line_breaks(self, text)
   if self.config.hard_breaks then return (text:gsub(" *\\?\n", "<br/>")) end
   return (text:gsub("  +\n", " <br/>\n"):gsub("\\\n", "<br/>\n"))
end

-- perform all span level transforms.
function LibMarkdown.span_transform(self, text)
   text = self:code_spans(text)
   text = self:escape_special_chars(text)
   text = self:footnote_refs(text)
   text = self:images(text)
   text = self:anchors(text)
   text = self:auto_links(text)
   text = self:bare_links(text)
   text = self:shortcodes(text)
   text = self:amps_and_angles(text)
   text = self:emphasis(text)
   text = self:line_breaks(text)
   return text
end

----------------------------------------------------------------------
-- markdown
----------------------------------------------------------------------

-- cleanup the text by normalizing some possible variations to make further
-- processing easier.
function LibMarkdown.cleanup(self, text)
   -- standardize line endings
   text = text:gsub("\r\n", "\n")  -- dos to unix
   text = text:gsub("\r", "\n")    -- mac to unix

   -- convert all tabs to spaces
   text = LibMarkdown.detab(text) -- lmd: are tabs even a thing in wow?

   -- strip lines with only spaces and tabs
   while true do
      local subs
      text, subs = text:gsub("\n[ \t]+\n", "\n\n")
      if subs == 0 then break end
   end

   return "\n" .. text .. "\n"
end

-- strips link definitions from the text and stores the data in a lookup table.
function LibMarkdown.strip_link_definitions(text)
   local linkdb = {}

   local function link_def(id, url, title)
      id = id:match("%[(.+)%]")
      if not id then return nil end -- "[]: x" defines nothing
      id = id:lower()
      linkdb[id] = linkdb[id] or {}
      -- backslash escapes apply in the url, as in an inline link: Interface\\ICONS is Interface\ICONS
      if url then url = url:gsub("\\(%p)", "%1") end
      linkdb[id].url = url or linkdb[id].url
      linkdb[id].title = title or linkdb[id].title
      return ""
   end

   local def_no_title = "\n ? ? ?(%b[]):[ \t]*\n?[ \t]*<?([^%s>]+)>?[ \t]*"
   local def_title1 = def_no_title .. "[ \t]+\n?[ \t]*[\"'(]([^\n]+)[\"')][ \t]*"
   local def_title2 = def_no_title .. "[ \t]*\n[ \t]*[\"'(]([^\n]+)[\"')][ \t]*"
   local def_title3 = def_no_title .. "[ \t]*\n?[ \t]+[\"'(]([^\n]+)[\"')][ \t]*"

   text = text:gsub(def_title1, link_def)
   text = text:gsub(def_title2, link_def)
   text = text:gsub(def_title3, link_def)
   text = text:gsub(def_no_title, link_def)
   return text, linkdb
end

----------------------------------------------------------------------
-- footnotes
----------------------------------------------------------------------

-- Footnotes: "[^id]: note" defines one, and [^id] refers to it. Each referenced note gets a
-- number, in the order the text first refers to it; the reference shows as [1], and the notes
-- are listed after a rule at the end of the document. A definition's text can go on in lines
-- indented under it. Ids aren't case-sensitive.

-- removes the footnote definitions from text (outside fenced code) into self.footnotes
function LibMarkdown.strip_footnote_definitions(self, text)
   local notes = { defs = {}, numbers = {}, order = {} }
   self.footnotes = notes
   local out, fence, current = {}, nil, nil
   for _, line in ipairs(LibMarkdown.split(text)) do
      local id, note = nil, nil
      if fence then
         if LibMarkdown.fence_closes(line, fence) then fence = nil end
      elseif LibMarkdown.fence_open(line) then
         fence = LibMarkdown.fence_open(line)
      else
         id, note = line:match("^ ? ? ?%[%^([^%]]+)%]:[ \t]*(.*)$")
      end
      if id then
         current = id:lower()
         notes.defs[current] = note
      elseif current and line:match("^  +%S") then
         notes.defs[current] = notes.defs[current] .. "\n" .. line:match("^%s*(.-)%s*$")
      else
         current = nil
         table.insert(out, line)
      end
   end
   return table.concat(out, "\n")
end

-- numbers the defined footnotes in the order text refers to them, skipping fenced code
function LibMarkdown.number_footnotes(self, text)
   local notes, fence = self.footnotes, nil
   if not next(notes.defs) then return end
   for _, line in ipairs(LibMarkdown.split(text)) do
      if fence then
         if LibMarkdown.fence_closes(line, fence) then fence = nil end
      elseif LibMarkdown.fence_open(line) then
         fence = LibMarkdown.fence_open(line)
      else
         for id in line:gmatch("%[%^([^%]]+)%]") do
            id = id:lower()
            if notes.defs[id] and not notes.numbers[id] then
               table.insert(notes.order, id)
               notes.numbers[id] = #notes.order
            end
         end
      end
   end
end

function LibMarkdown.footnote_marker(self, n)
   return self.config.footnote_ref .. n .. self.config["/footnote_ref"]
end

-- replaces each reference to a defined footnote with its number
function LibMarkdown.footnote_refs(self, text)
   local notes = self.footnotes
   if not (notes and notes.order[1]) then return text end
   return (text:gsub("%[%^([^%]]+)%]", function(id)
      local n = notes.numbers[id:lower()]
      if n then return self:add_escape(self:footnote_marker(n)) end
   end))
end

-- the notes, for the end of the document
function LibMarkdown.footnote_section(self)
   local notes = self.footnotes
   if not (notes and notes.order[1]) then return "" end
   local out = { self.config.footnotes }
   for n, id in ipairs(notes.order) do
      table.insert(out, self.config.footnote .. self:footnote_marker(n) .. self.config.ensp ..
                        self:span_transform(notes.defs[id]) .. self.config["/footnote"])
   end
   return "\n\n" .. table.concat(out, "\n") .. "\n"
end

-- main markdown processing function
function LibMarkdown.markdown(self, text)
   self:init_hash(text)
   self:init_escape_table()
   self.pd.blocks = {}
   self.fence = nil
   self.list_depth = 0
   self.quote_depth = 0
   self.quote_in_list = false
   self.grid_mark = nil
   self.measure_failed = false

   text = self:cleanup(text)
   text = self:protect(text)
   text = self:strip_footnote_definitions(text)
   text, self.link_database = self.strip_link_definitions(text)
   self:number_footnotes(text)
   text = self:block_transform(text)
   text = text .. self:footnote_section()
   text = self:unescape_special_chars(text)
   text = self:entities(text)
   text = self.escape_naked_angles(text) -- raw html blocks skip the span transforms
   text = self.flatten_blocks(text)
   if self.grid_mark then text = text:gsub("%s*" .. self.grid_mark, "") end
   text = self.last_minute_lmd_fixes(text) -- LMD: added
   return text
end

-- each overlay config's get_base, so a config's settings can be listed down to the library's.
-- Kept on the library, so a newer copy still knows the renderers an older one made.
LibMarkdown.config_bases = LibMarkdown.config_bases or setmetatable({}, { __mode = "k" })
local config_bases = LibMarkdown.config_bases

-- returns a config table holding settings, that falls back to the table get_base() returns
local function overlay_config(get_base, settings)
   local config = setmetatable({}, { __index = function(_, k) return get_base()[k] end })
   for k, v in pairs(settings or {}) do config[k] = v end
   config_bases[config] = get_base
   return config
end

-- a string holding every setting config has, its own and those it falls back to
local function config_signature(config)
   local seen, keys = {}, {}
   local function add(t)
      for k in pairs(t) do
         if not seen[k] then seen[k] = true; keys[#keys + 1] = k end
      end
   end
   local t = config
   while t do
      add(t)
      t = config_bases[t] and config_bases[t]()
   end
   -- every config falls back to the library's, even one made by an older copy
   add(LibMarkdown.config)
   for i, k in ipairs(keys) do keys[i] = tostring(k) end
   table.sort(keys)
   for i, k in ipairs(keys) do
      local value = tostring(config[k])
      -- what the font and scale are now: a font object can change, and a { file, size, flags }
      -- table can be a new one each time
      if k == "table_font" then
         local file, size, flags = LibMarkdown.resolve_font(config[k])
         value = file and (file .. ":" .. size .. ":" .. flags .. ":" .. LibMarkdown.table_scale(config)) or ""
      end
      keys[i] = k .. "=" .. value
   end
   return table.concat(keys, "\1")
end

-- Rendered documents, by their settings and text, so showing a document again doesn't render
-- it again. Changing any setting changes the key. A newer copy of the library starts its own.
LibMarkdown.render_cache, LibMarkdown.render_cache_count, LibMarkdown.render_cache_limit = {}, 0, 20

function LibMarkdown.cached_markdown(self, text)
   local key = config_signature(self.config) .. "\0" .. text
   local html = LibMarkdown.render_cache[key]
   if not html then
      html = self:markdown(text)
      if self.measure_failed then return html end
      if LibMarkdown.render_cache_count >= LibMarkdown.render_cache_limit then
         LibMarkdown.render_cache, LibMarkdown.render_cache_count = {}, 0
      end
      LibMarkdown.render_cache[key] = html
      LibMarkdown.render_cache_count = LibMarkdown.render_cache_count + 1
   end
   return html
end

-- returns a renderer with its own config: settings, then the library's config for anything
-- settings leaves out. Use it instead of changing LibStub(...).config, which every AddOn shares.
--   local md = LibStub("LibSimpleHTMLMarkdown-1.0"):New({ em = "|cffff9966", ["/em"] = "|r" })
--   frame:SetText(md:ToHTML(text))
-- The renderer keeps working, and picks up new defaults, when a newer copy of the library loads.
function LibMarkdown.New(_, settings)
   local instance = setmetatable({}, { __index = LibMarkdown })
   instance.config = overlay_config(function() return LibMarkdown.config end, settings)
   return instance
end

function LibMarkdown.ToHTML(self, param, options)
     local ERRMESSAGE = "[" .. MARKDOWN10 .. "]: " .. ":ToHTML() requires a string or list of strings."
     local param_type = type(param)

     -- options apply to this call only, over the renderer's own config
     if type(options) == "table" then
        local base = self.config
        self = setmetatable({ config = overlay_config(function() return base end, options) }, { __index = self })
     end

     local text
     if param_type == "string" then
        text = param
     elseif param_type == "table" then
        for _, item in ipairs(param) do
           if type(item) ~= "string" then print(ERRMESSAGE) return "" end
        end
        text = table.concat(param, "\n")
     else
        print(ERRMESSAGE)
        return ""
     end

     return self.config.html .. self.config.body .. self:safe_markdown(text) .. self.config["/body"] .. self.config["/html"]
  end

-- returns settings for text shown in frame, a SimpleHTML: what tables need to align their columns,
-- read from the frame (its p font, width, scale, and hyperlink format), then the settings given.
-- A value the renderer's own config has is kept. Set the frame's fonts and width first, and render
-- the text again if they change.
function LibMarkdown.FrameSettings(self, frame, settings)
   local out = {}
   local function read(key, method, ...)
      if self.config[key] or not frame[method] then return end
      local ok, value, size, flags = pcall(frame[method], frame, ...)
      if not ok or not value then return end
      if key == "table_font" then
         out[key] = { value, size, flags }
      elseif value ~= 0 then -- a frame that isn't laid out yet has no width
         out[key] = value
      end
   end
   read("table_font", "GetFont", "p")
   read("table_width", "GetWidth")
   read("table_scale", "GetEffectiveScale")
   read("table_link_format", "GetHyperlinkFormat")
   for k, v in pairs(settings or {}) do out[k] = v end
   return out
end

-- renders text and shows it in frame, a SimpleHTML, with its tables fitted to the frame. Returns
-- the html.
function LibMarkdown.SetText(self, frame, text, settings)
   local html = self:ToHTML(text, self:FrameSettings(frame, settings))
   frame:SetText(html)
   return html
end

-- Renders text; if that fails, reports the error through WoW's error handler (so BugSack and the
-- like catch it) and returns the text as plain paragraphs instead, so a bug here can't break the
-- frame showing it. Set LibStub("LibSimpleHTMLMarkdown-1.0").raise_errors to true to get the
-- error itself, as the tests do.
function LibMarkdown.safe_markdown(self, text)
   if LibMarkdown.raise_errors then return self:cached_markdown(text) end
   local ok, html = pcall(self.cached_markdown, self, text)
   if ok then return html end
   local handler = geterrorhandler and geterrorhandler()
   if handler then
      pcall(handler, "[" .. MARKDOWN10 .. "]: couldn't render markdown: " .. tostring(html))
   end
   return LibMarkdown.plain_text_html(text)
end

-- text as paragraphs of plain text: markup characters shown as themselves, blank lines between
-- paragraphs, and other line breaks kept
function LibMarkdown.plain_text_html(text)
   text = text:gsub("\r\n?", "\n"):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub("|", "||")
   local out = {}
   for paragraph in (text .. "\n\n"):gmatch("(.-)\n%s*\n") do
      if paragraph:find("%S") then table.insert(out, "<p>" .. paragraph:gsub("\n", "<br />") .. "</p>") end
   end
   return table.concat(out, "\n")
end

-- Game links are ordinary links to a game link: [Fireball](spell:133), [Hearthstone](item:6948),
-- [Honor](currency:1792), or [Level 10](achievement:6). SimpleHTML hands the link ("spell:133")
-- to the frame's hyperlink scripts, and these show the game's tooltip for it:
--   html:SetScript("OnHyperlinkEnter", function(self, link) LSHM:ShowLinkTooltip(self, link) end)
--   html:SetScript("OnHyperlinkLeave", function() LSHM:HideLinkTooltip() end)
LibMarkdown.game_link_types = { spell = true, item = true, currency = true, achievement = true }

-- shows the tooltip for a game link next to owner; returns true if link is one
function LibMarkdown.ShowLinkTooltip(_, owner, link)
   local kind, id = (link or ""):match("^(%a+):(%d+)")
   if not (kind and LibMarkdown.game_link_types[kind] and GameTooltip) then return false end
   -- an achievement's tooltip needs its full link, with the player's progress
   if kind == "achievement" and GetAchievementLink then
      local full = GetAchievementLink(tonumber(id))
      link = full and full:match("|H(.-)|h") or link
   end
   GameTooltip:SetOwner(owner, "ANCHOR_CURSOR")
   local ok = pcall(GameTooltip.SetHyperlink, GameTooltip, link)
   if ok then GameTooltip:Show() else GameTooltip:Hide() end
   return ok
end

function LibMarkdown.HideLinkTooltip()
   if GameTooltip then GameTooltip:Hide() end
end

function LibMarkdown.ShowConfig(self)
    -- a renderer from :New() lists the library's keys as well as its own
    local keys, seen = {}, {}
    for _, t in ipairs({ LibMarkdown.config, self.config }) do
       for k in pairs(t) do if not seen[k] then seen[k] = true table.insert(keys, k) end end
    end
    table.sort(keys)
    print("config = {")
    for _, k in ipairs(keys)
    do print(self.config.nbsp .. "['" .. k .. "'] = '" .. tostring(self.config[k]) .. "',")
    end
    print("}")
  end

LibMarkdown.ToHtml = LibMarkdown.ToHTML
