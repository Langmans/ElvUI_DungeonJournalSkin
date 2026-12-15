# ElvUI Dungeon Journal Skin

An ElvUI plugin that puts Exehn's **Dungeon Journal** (`ForeverDungeonJournal`) in ElvUI's look, for
WoW: Forever.

> [!NOTE]
> **Inspiration:** I use Exehn's Dungeon Journal in an ElvUI interface and wanted it to look like
> the rest of it.

- **Windows**: the journal, its options, the run log, the run tracker, and the menus and popups.
- **Lists and buttons**: flat rows, ElvUI's buttons, tabs, check boxes, text boxes, scroll bars and
  status bars. What is picked or under the pointer is in ElvUI's value colour.
- **Colours that say something stay**: an item's quality, a faction, a finished quest, the pictures
  of the dungeons. The brown themes per dungeon make way for one neutral theme.
- **Quest pages**: light text on a dark page instead of ink on parchment.
- **Font**: ElvUI's, at the journal's own sizes. Chinese and Korean text keeps the journal's fonts.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the windows and
  menus get its shadow.

Not skinned: the waypoint arrow, pins on the maps, the minimap button, the journal's buttons on the
group finder, the RPG mode's parchment pages, and three small popups (the list of bosses to jump to,
the notes on a map's path, and the card you drag in edit mode).

## Use

`/ec` > **Dungeon Journal Skin**: dark quest pages and ElvUI's font (both need a reload), opaque or
see-through windows, and the shadows.

While the dark quest pages are on, the journal's own **Dark mode** option shows as on and does
nothing; what you had chosen there stays saved.

## How it works

The journal has no skin API. It keeps its namespace in the global `ForeverDungeonJournal_NS`.

- `Watch.lua` finds the frames. The journal tells nobody when it makes one, so ten times a second it
  looks for the windows still awaited, and compares the number of children of the frames it watches;
  only a frame that got more, and shows, is gone through.
- `Skin.lua` knows a frame's kind by the Blizzard template it comes from or by its backdrop
  (`Skin.Kind`) and paints it once, mostly with ElvUI's own handlers. The journal colours its
  backdrops again and again, and those colours carry meaning, so they are translated: brown and
  grey become ElvUI's backdrop and border, gold becomes the value colour, a light brown back on a
  button becomes a lit one, and every other colour passes as it is.
- `Look.lua` replaces the colours in the journal's `THEMES`, answers for its `IsDarkMode` (which also
  turns the ink of the quest pages light) and gives its font objects ElvUI's font file.
- `Journal.lua` lists the windows and hides the parchment and other art of the main window.
- `Debug.lua` logs what the plugin finds, with _DebugLog installed: a tab of its own under `/dl`.

Everything is painted again after `E:UpdateMedia` and after an option changes.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI, Blizzard's
templates and the journal; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
