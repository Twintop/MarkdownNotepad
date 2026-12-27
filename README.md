# Markdown Notepad

Notes for *World of Warcraft*, written in Markdown and rendered in game with
[LibSimpleHTMLMarkdown](https://github.com/Twintop/LibSimpleHTMLMarkdown).

Found a bug, or have an idea? [Open an issue](https://github.com/Twintop/MarkdownNotepad/issues).

## Features

- **An editor** with a monospace font (JetBrains Mono), line numbers, syntax coloring, undo and
  redo, and a live preview beside it that you can hide. The window moves and resizes, and the
  divider between the editor and the preview drags.
- **A toolbar** that formats the selection or inserts at the cursor: headings, bold, italic,
  strikethrough, highlight, code, code blocks, lists, task lists, quotes, rules, tables, links,
  images, raid target and role icons, alerts, footnotes, definitions, and links to other notes.
- **Tables in columns.** A table's cells line up in columns, in the preview and in pinned
  notes, laid out for the window's width and the font size. A table too wide for its window
  shows each row's cells with a separator between them.
- **Line breaks as you typed them.** Each line break in a note shows in the preview and pinned
  notes, and a blank line is an empty line, so pasted plain text looks as it did. Turn off *Keep
  line breaks* in Settings for Markdown's own rule: lines join into one paragraph unless one ends
  with two spaces.
- **Account or character notes.** Every note is saved account-wide, so any character can open
  any note. An account note is listed for all your characters; a character note is listed for
  the character it belongs to, and your other characters find it under *Other characters*.
- **Pinned notes**: any note in a window of its own that stays on screen while you play. Unlocked,
  it has a title bar (its title, and edit, lock, settings, and close) to move it by, and a size
  grip. Locked with the padlock, it's only the rendered note on a background: it stays in place,
  and clicks go through it to the game. The mouse wheel still scrolls it; hold Alt over it to use
  it, or right-click *Unpin* in the editor for its settings. Each one has its own background
  opacity, and can fade when the mouse isn't over it. Pinned notes come back at your next login.
- **To-do lists you can check off.** Click the box of a task (`- [ ] Buy flasks`) in the preview
  or in a pinned note to check it, and again to clear it. A locked pinned note takes that click
  too, and no other.
- **Lists you can reorder.** Put the mouse over a list item, in the preview or in a pinned note,
  and a grip shows to its left. Drag the item by the grip, up or down its list: it moves as you
  go, with its other lines and the items inside it, and a numbered list stays in order. Bullets
  with numbers right after them are one list to drag in. Let go to leave it there, or right-click to put it back. A locked pinned note keeps its items where
  they are.
- **Game links**: shift-click a spell or item while you type (or drag one onto the editor) to
  insert `[Fireball](spell:133)`, which shows the game's tooltip. `[Raid plan](note:Raid Plan)`
  links to another note.
- **Autosave**: your changes are saved a moment after you stop typing, and when you open another
  note, close the editor, or log out. With *Autosave* off in Settings, changes are saved when you
  press Save; the ones you haven't saved are kept through a logout or `/reload`, and you're asked
  before they're lost.
- **Save Copy** saves a note as a new note ("Title (copy)") and edits that one. With autosave
  off, the copy takes the changes you haven't saved, and the note you started from keeps what it
  had at its last save.

## Using it

Open the editor with `/mdn`, a key binding (*Key Bindings > AddOns*), or the AddOn compartment
on the minimap.

| Command | Does |
| --- | --- |
| `/mdn` | Show or hide the editor |
| `/mdn new` | Start a new note |
| `/mdn edit <title>` | Open a note in the editor |
| `/mdn show <title>` | Pin a note on screen |
| `/mdn hide` | Close every pinned note |
| `/mdn unlock` | Make every pinned note movable and clickable again |
| `/mdn list` | List your notes |
| `/mdn reset` | Put the windows back in the middle of the screen |
| `/mdn news` | Show what's new |

| Key | Does |
| --- | --- |
| Ctrl-S | Save |
| Ctrl-Shift-S | Save a copy |
| Ctrl-Z, Ctrl-Y | Undo, redo |
| Ctrl-B, Ctrl-I, Ctrl-K | Bold, italic, link |
| Tab, Shift-Tab | Indent, outdent (nests list items) |
| Enter in a list | Starts the next item; on an empty item, ends the list |

## Development

`tests/run_tests.py` tests the text model and the formatting actions, replays random typing
sessions through the editor against a reference, and loads the whole AddOn against a mock of
the WoW API to drive its windows. It needs Python and [lupa](https://pypi.org/project/lupa/)
(`pip install lupa`). With the Ketho WoW API extension for VS Code installed, the mock accepts
only widget methods the real API has.

Text shown to players is in `Localization/`: `enUS.lua` has every string in English, under a
key the code looks it up by (`L["SaveCopy"]`), and each locale's file replaces the ones it
translates. The tests check that every key the code uses has an English text, and that every
English text is used.

LibSimpleHTMLMarkdown is embedded in `Libs/`. `build/README.md` covers the checks every push
runs, updating the library, and releasing.

The editor font is JetBrains Mono, under the SIL Open Font License (`Media/Fonts/JetBrainsMono-OFL.txt`).
