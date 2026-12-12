-- Where the journal's frames are: its windows and menus by global name, a few popups by their key in
-- its namespace, and the art of its main and options windows.

local _, ns = ... ---@type string, DungeonJournalSkinNamespace
local Skin, Watch = ns.Skin, ns.Watch

local Journal = {}
ns.Journal = Journal

-- The windows and menus on UIParent, and the journal's parts on the world map.
local WINDOWS = {
    "FDJExportFrame",
    "ForeverDungeonJournalCopyBox",
    "ForeverDungeonJournalCrateContents",
    "ForeverDungeonJournalFavouriteContextMenu",
    "ForeverDungeonJournalFavourites",
    "ForeverDungeonJournalLFGMenu",
    "ForeverDungeonJournalLivePosPopup",
    "ForeverDungeonJournalModeChooser",
    "ForeverDungeonJournalNotice",
    "ForeverDungeonJournalOnyxiaMenu",
    "ForeverDungeonJournalOnyxiaPopup",
    "ForeverDungeonJournalPvPMenu",
    "ForeverDungeonJournalQuestRowMenu",
    "ForeverDungeonJournalRealsMenu",
    "ForeverDungeonJournalResetAsk",
    "ForeverDungeonJournalResetUIAsk",
    "ForeverDungeonJournalRPGConfirm",
    "ForeverDungeonJournalRPGDone",
    "ForeverDungeonJournalRunLog",
    "ForeverDungeonJournalRunLogMenu",
    "ForeverDungeonJournalRunTracker",
    "ForeverDungeonJournalSleepingBagMenu",
    "ForeverDungeonJournalSmallMap",
    "ForeverDungeonJournalSmallMapButton",
    "ForeverDungeonJournalTierMenu",
    "ForeverDungeonJournalTierSourceTip",
    "ForeverDungeonJournalTrackerClosedNotice",
    "ForeverDungeonJournalTrackerMenu",
    "ForeverDungeonJournalWorldMapToggle",
}

-- The popups without a name.
local POPUPS = { "bossHint", "browseHint", "foreverHint", "setStrip", "trackerHint" }

-- The main window's art: the strip over its top and the parchment on its panels.
local ART = {
    "topStrip",
    "topStripLine",
    "topStripBottomLine",
    "homeParchment",
    "contentParchment",
    "headerParchment",
    "leftParchment",
    "rightParchment",
    "questLeftParchment",
    "questRightParchment",
}

-- The tabs over a dungeon's page.
local TABS = { "bossesTab", "questsTab", "mapTab", "dungeonRouteButton" }

---The journal's main window.
---@param found Frame
local function mainWindow(found)
    local frame = found --[[@as DungeonJournalFrame]]
    for _, key in ipairs(ART) do
        local art = frame[key] --[[@as Texture?]]
        if art then art:Hide() end
    end
    Skin.HideTextures(frame.routePanel, "BACKGROUND")
    if ns.db().darkQuests then
        frame.questParchment:Hide()
        for _, edge in ipairs(frame.questInsetEdges) do
            edge:Hide()
        end
    end
    Skin.Window(frame)
    for _, key in ipairs(TABS) do
        Skin.Tab(frame[key] --[[@as Frame]])
    end
end

---The journal's options window: lines drawn round it, and a copy of the game's own window border.
---@param found Frame
local function settingsWindow(found)
    local panel = found --[[@as DungeonJournalSettings]]
    Skin.HideTextures(panel)
    if panel.fdjNine then panel.fdjNine:Hide() end
    Skin.Window(panel)
end

---Says what to look for.
function Journal.Start()
    Watch.Await(_G, "ForeverDungeonJournalFrame", mainWindow)
    Watch.Await(_G, "ForeverDungeonJournalSettings", settingsWindow)
    for _, name in ipairs(WINDOWS) do
        Watch.Await(_G, name, Skin.Window)
    end
    for _, key in ipairs(POPUPS) do
        Watch.Await(ns.FDJ, key, Skin.Window)
    end
end
