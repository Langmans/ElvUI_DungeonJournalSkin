local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "Dungeon Journal Skin"
L.DESC = "Exehn's Dungeon Journal in ElvUI's look: its windows, menus, lists, buttons and quest pages."

L.darkQuests_TITLE = "Dark quest pages"
L.darkQuests_DESC = "Quest pages with light text on ElvUI's backdrop instead of ink on parchment. While this is on, the journal's own Dark mode option does nothing. Needs a reload."
L.font_TITLE = "ElvUI's font"
L.font_DESC = "The journal's text in ElvUI's font, at the journal's own sizes. Needs a reload."
L.opaque_TITLE = "Opaque"
L.opaque_DESC = "Windows and menus without ElvUI's see-through backdrop, so what is behind them does not show through the text."
L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round the windows and menus, while that addon's own shadows are on."
-- stylua: ignore end
