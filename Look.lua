-- What of the journal's look is not on a frame but in its namespace: a theme of colours for every
-- dungeon, its dark mode, and its own font objects.

local _, ns = ... ---@type string, DungeonJournalSkinNamespace
local E = ElvUI[1]

local Look = {}
ns.Look = Look

local DARK, GOLD = { 0.1, 0.1, 0.1, 1 }, { 1, 0.82, 0 }

-- One theme for every dungeon. Skin.lua translates the backs and borders, so these only have to
-- tell a picked row from the others; the last three are the colours of text.
local theme = {
    frame = DARK,
    content = DARK,
    header = DARK,
    left = DARK,
    right = DARK,
    row = DARK,
    lootRow = DARK,
    rowSelected = { 0.3, 0.3, 0.3, 1 },
    border = { 0.3, 0.3, 0.3, 1 },
    title = GOLD,
    text = { 1, 1, 1 },
    muted = { 0.7, 0.7, 0.7 },
} ---@type table<string, number[]>

-- The alphabets ElvUI's fonts have; the journal's fonts for the others stay.
local ALPHABETS = { "roman", "russian" }

local function applyTheme()
    for _, own in pairs(ns.FDJ.THEMES) do
        for key, color in pairs(theme) do
            own[key] = color
        end
    end
end

---@return boolean
local function isDark()
    return true
end

---Gives the journal's fonts ElvUI's font file, each at its own size and outline.
function Look.Fonts()
    if not ns.db().font then return end
    for _, family in pairs(ns.FDJ.OwnFontObjects) do
        for _, alphabet in ipairs(ALPHABETS) do
            local font = family:GetFontObjectForAlphabet(alphabet)
            local _, size, flags = font:GetFont()
            font:SetFont(E.media.normFont, size, flags)
        end
    end
end

---Sets the themes, the dark quest pages and the fonts. The journal runs DarkModeThemes each time
---before it reads its theme, and that may put a dungeon's own colours back. Its dark mode also turns
---the ink of the quest pages light; answering for IsDarkMode leaves the player's own choice in the
---journal's options as it was saved.
function Look.Start()
    applyTheme()
    hooksecurefunc(ns.FDJ, "DarkModeThemes", applyTheme)
    if ns.db().darkQuests then ns.FDJ.IsDarkMode = isDark end
    Look.Fonts()
end
