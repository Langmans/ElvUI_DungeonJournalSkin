-- Development dependencies only: the test tools, pinned. ElvUI_DungeonJournalSkin itself is not a rock.
-- `luarocks install --only-deps elvui_dungeonjournalskin-dev-1.rockspec` installs them, locally
-- (tests/setup-lua.ps1) and in CI alike.
rockspec_format = "3.0"
package = "elvui_dungeonjournalskin"
version = "dev-1"
source = { url = "git+https://github.com/Langmans/ElvUI_DungeonJournalSkin.git" }
description = { summary = "ElvUI_DungeonJournalSkin's test tooling", license = "MIT" }
dependencies = {
    "lua ~> 5.1",
    "busted == 2.2.0",
    "luacov == 0.17.0",
    "luacov-reporter-lcov == 0.2",
}
build = { type = "builtin", modules = {} }
