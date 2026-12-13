-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). At login, with Dungeon Journal loaded, Look.lua sets its themes, quest pages and
-- fonts, and Journal.lua says which frames Watch.lua looks for.

local NAME, ns = ... ---@type string, DungeonJournalSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME

P[NAME] = {
    darkQuests = true,
    font = true,
    opaque = true,
    shadow = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return DungeonJournalSkinSettings
function ns.db()
    return E.db[NAME] --[[@as DungeonJournalSkinSettings]]
end

---Paints everything skinned again with the current settings and ElvUI's media.
function ns.Update()
    if not ns.FDJ then return end
    ns.Look.Fonts()
    ns.Skin.Refresh()
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    local journal = _G.ForeverDungeonJournal_NS
    if not journal then
        ns.Log("start", "Dungeon Journal", "not loaded")
        return
    end
    ns.Log("start", "Dungeon Journal found")
    ns.FDJ = journal
    ns.Look.Start()
    ns.Journal.Start()
    ns.Watch.Start()
end

E:RegisterModule(M:GetName())
