-- The plugin's page in ElvUI's options (/ec > Dungeon Journal Skin): every option read and written by
-- its own key in the profile. The quest pages and the fonts ask for a reload: what they change in the
-- journal does not come off again.

local NAME, ns = ... ---@type string, DungeonJournalSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)

---@param info string[]
---@return boolean
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean]]
end

---@param info string[]
---@param value boolean
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---@param info string[]
---@param value boolean
local function setAndReload(info, value)
    ns.db()[info[#info]] = value
    E.ShowPopup = true
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not LibStub("LibElvLook-1.0"):HasShadowAddon()
end

---Adds the page; LibElvUIPlugin calls it once ElvUI_Options is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.darkQuests = ACH:Toggle(L.darkQuests_TITLE, L.darkQuests_DESC, 2, nil, nil, "full", nil, setAndReload)
    page.args.font = ACH:Toggle(L.font_TITLE, L.font_DESC, 3, nil, nil, "full", nil, setAndReload)
    page.args.opaque = ACH:Toggle(L.opaque_TITLE, L.opaque_DESC, 4, nil, nil, "full")
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 5, nil, nil, "full", nil, nil, noShadow)
    E.Options.args[NAME] = page
end
