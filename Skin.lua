-- The painters. A frame is matched to a kind (Skin.Kind) by the Blizzard template it comes from, or
-- by its backdrop, and painted once. The journal goes on colouring its backdrops, and those colours
-- say what is picked, an item's quality, a faction: they are translated each time (backColor and
-- borderColor), and translated again by Refresh.

local _, ns = ... ---@type string, DungeonJournalSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins
local look = LibStub("LibElvLook-1.0") ---@type LibElvLook

local Skin = {}
ns.Skin = Skin

-- The kinds of part the skin knows.
Skin.kinds = {
    bar = "bar",
    button = "button",
    checkBox = "checkBox",
    close = "close",
    editBox = "editBox",
    panel = "panel",
    portrait = "portrait",
    scrollBar = "scrollBar",
    slider = "slider",
    trimBar = "trimBar",
}
local kinds = Skin.kinds

-- Where the journal's colours get another meaning.
local GREY = 0.06 -- less than this between the highest and the lowest channel is a grey
local BROWN = 0.55 -- brown and gold have at least this much green for their red; an orange has less
local BRIGHT = 0.7 -- from here a brown border is gold: picked, or under the pointer
local LIT, WHITE = 0.19, 0.9 -- a button's back this light is lit; white is one never coloured
local GLOW = 0.3 -- a back fainter than this is a glow over something else, or none
-- How much of the value colour a lit button's back has, and the overlay of a button that is on.
local LIT_SHARE, OVERLAY_ALPHA = 0.35, 0.3

-- The quest log's blue glow, the highlight of most of the journal's rows and flat buttons. The
-- client may answer GetTexture with a number, so it is compared with that of a texture given it.
local titleHighlight = CreateFrame("Frame"):CreateTexture()
titleHighlight:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")

-- The panels painted, with the journal's own colours.
local panels = setmetatable({}, { __mode = "k" }) ---@type table<Frame, DungeonJournalSkinPanel>
-- The status bars painted.
local bars = setmetatable({}, { __mode = "k" }) ---@type table<StatusBar, boolean>
-- The overlays of the buttons that can be on.
local overlays = setmetatable({}, { __mode = "k" }) ---@type table<Frame, Texture>
-- While the skin itself colours a panel, which the hooks on it leave alone.
local painting = false

-- The keys of a backdrop's pieces, which are textures of the frame that has it.
local PIECES = {
    "Center",
    "TopEdge",
    "BottomEdge",
    "LeftEdge",
    "RightEdge",
    "TopLeftCorner",
    "TopRightCorner",
    "BottomLeftCorner",
    "BottomRightCorner",
}

---@param frame Frame
---@param region Region
---@return boolean
local function isBackdrop(frame, region)
    if not frame.backdropInfo then return false end
    for _, key in ipairs(PIECES) do
        if frame[key] == region then return true end
    end
    return false
end

---Makes a frame's own textures invisible, but for its backdrop: all of them, or those on one draw
---layer.
---@param frame Frame
---@param layer string?
function Skin.HideTextures(frame, layer)
    for _, region in ipairs({ frame:GetRegions() }) do
        local wanted = region:IsObjectType("Texture") and (not layer or region:GetDrawLayer() == layer)
        if wanted and not isBackdrop(frame, region) then region:SetAlpha(0) end
    end
end

---@param r number
---@param g number
---@param b number
---@return boolean
local function isGrey(r, g, b)
    return math.max(r, g, b) - math.min(r, g, b) < GREY
end

---@param r number
---@param g number
---@param b number
---@return boolean
local function isBrown(r, g, b)
    return r >= g and g >= b and g >= r * BROWN
end

---The colour for a back the journal gave a colour: ElvUI's for a brown or a grey, with ElvUI's value
---colour in it on a button that is lit; any other colour, and a glow, as it is.
---@param panel DungeonJournalSkinPanel
---@return number r, number g, number b, number a
local function backColor(panel)
    local r, g, b, a = panel.r, panel.g, panel.b, panel.a
    if a < GLOW or not (isGrey(r, g, b) or isBrown(r, g, b)) then return r, g, b, a end
    if panel.button then
        local light = 0.299 * r + 0.587 * g + 0.114 * b
        if light >= LIT and light < WHITE then
            local c = E.media.rgbvaluecolor
            return c.r * LIT_SHARE, c.g * LIT_SHARE, c.b * LIT_SHARE, 1
        end
        local c = E.media.backdropcolor
        return c.r, c.g, c.b, 1
    end
    local c = E.media.backdropfadecolor
    return c.r, c.g, c.b, panel.window and ns.db().opaque and 1 or c.a or 1
end

---The colour for a border the journal gave a colour: ElvUI's border for a brown or a grey (the
---white of a common item too, as ElvUI has it), ElvUI's value colour for gold; any other colour as it
---is.
---@param panel DungeonJournalSkinPanel
---@return number r, number g, number b, number a
local function borderColor(panel)
    local r, g, b, a = panel.br, panel.bg, panel.bb, panel.ba
    local grey = isGrey(r, g, b)
    if not (grey or isBrown(r, g, b)) then return r, g, b, a end
    local c = not grey and r >= BRIGHT and E.media.rgbvaluecolor or E.media.bordercolor
    return c.r, c.g, c.b, a
end

---@param frame Frame
---@param panel DungeonJournalSkinPanel
local function paintColors(frame, panel)
    painting = true
    frame:SetBackdropColor(backColor(panel))
    frame:SetBackdropBorderColor(borderColor(panel))
    painting = false
end

---ElvUI's backdrop in the translated colours. ElvUI's own updates pass it by (ignoreUpdates):
---Refresh does that.
---@param frame Frame
---@param panel DungeonJournalSkinPanel
local function paintPanel(frame, panel)
    painting = true
    frame:SetTemplate(panel.button and "Default" or "Transparent", nil, true)
    painting = false
    paintColors(frame, panel)
    if panel.window then look:SetShadow(frame, ns.db().shadow) end
end

---@param frame Frame
---@param r number
---@param g number
---@param b number
---@param a number?
local function onBackColor(frame, r, g, b, a)
    if painting then return end
    local panel = panels[frame]
    panel.r, panel.g, panel.b, panel.a = r, g, b, a or 1
    paintColors(frame, panel)
end

---@param frame Frame
---@param r number
---@param g number
---@param b number
---@param a number?
local function onBorderColor(frame, r, g, b, a)
    if painting then return end
    local panel = panels[frame]
    panel.br, panel.bg, panel.bb, panel.ba = r, g, b, a or 1
    paintColors(frame, panel)
end

---@param frame Frame
---@param info table?
local function onBackdrop(frame, info)
    if painting or not info then return end
    paintPanel(frame, panels[frame])
end

---Remembers a frame as a panel, in white, as the client draws a backdrop nobody coloured.
---@param frame Frame
---@param window boolean a window or menu, not a panel in one
---@return DungeonJournalSkinPanel
local function addPanel(frame, window)
    local button = frame:IsObjectType("Button") or frame:IsObjectType("EditBox")
    local panel = { button = button, window = window, r = 1, g = 1, b = 1, a = 1, br = 1, bg = 1, bb = 1, ba = 1 }
    panels[frame] = panel
    return panel
end

---Puts ElvUI's backdrop on a frame and translates the colours the journal gives it.
---@param frame Frame
---@param window boolean
local function skinPanel(frame, window)
    local panel = addPanel(frame, window)
    local r, g, b, a = frame:GetBackdropColor()
    if r then
        panel.r, panel.g, panel.b, panel.a = r, g, b, a or 1
    end
    r, g, b, a = frame:GetBackdropBorderColor()
    if r then
        panel.br, panel.bg, panel.bb, panel.ba = r, g, b, a or 1
    end
    hooksecurefunc(frame, "SetBackdrop", onBackdrop)
    hooksecurefunc(frame, "SetBackdropColor", onBackColor)
    hooksecurefunc(frame, "SetBackdropBorderColor", onBorderColor)
    paintPanel(frame, panel)
end

---@param bar StatusBar
local function paintBar(bar)
    local r, g, b, a = bar:GetStatusBarColor()
    bar:SetStatusBarTexture(E.media.normTex)
    bar:SetStatusBarColor(r, g, b, a)
end

---@param overlay Texture
local function paintOverlay(overlay)
    local c = E.media.rgbvaluecolor
    overlay:SetColorTexture(c.r, c.g, c.b, OVERLAY_ALPHA)
end

---Lights a button up, as the art ElvUI took away did: for as long as the journal locks its highlight.
---@param button Frame
local function skinButton(button)
    S:HandleButton(button)
    local overlay = button:CreateTexture(nil, "BORDER")
    overlays[button] = overlay
    overlay:SetAllPoints()
    paintOverlay(overlay)
    overlay:Hide()
    hooksecurefunc(button, "LockHighlight", function()
        overlay:Show()
    end)
    hooksecurefunc(button, "UnlockHighlight", function()
        overlay:Hide()
    end)
end

---Lights one of the journal's page tabs up while its page shows. The journal disables that tab, at
---full alpha; a page the dungeon does not have has its tab disabled too, but faded. The alpha always
---comes last.
---@param tab Frame
function Skin.Tab(tab)
    ---@param _ Frame
    ---@param alpha number
    local function onAlpha(_, alpha)
        overlays[tab]:SetShown(alpha == 1 and not tab:IsEnabled())
    end
    hooksecurefunc(tab, "SetAlpha", onAlpha)
end

---Blizzard's window with a portrait: its art goes by name, for the journal puts pictures of its own
---among it. The template has no backdrop, nor the functions to ask its colours: ElvUI adds them.
---@param frame Frame
---@param window boolean
local function skinPortrait(frame, window)
    for _, part in ipairs({ frame, frame.Inset }) do
        if part.NineSlice then Skin.HideTextures(part.NineSlice) end
        if part.Bg then part.Bg:SetAlpha(0) end
    end
    if frame.TopTileStreaks then frame.TopTileStreaks:SetAlpha(0) end
    if frame.PortraitContainer then frame.PortraitContainer:SetAlpha(0) end
    paintPanel(frame, addPanel(frame, window))
end

---What kind of part a frame is.
---@param frame Frame
---@return string? kind one of Skin.kinds
function Skin.Kind(frame)
    if frame:IsObjectType("CheckButton") then return kinds.checkBox end
    if frame:IsObjectType("Slider") then return frame.ScrollUpButton and kinds.scrollBar or kinds.slider end
    if frame:IsObjectType("StatusBar") then return kinds.bar end
    if frame.backdropInfo then return kinds.panel end
    if frame:IsObjectType("EditBox") then return frame.Left and kinds.editBox or nil end
    if frame:IsObjectType("Button") then
        if frame.NarrationGetName then return kinds.close end -- UIPanelCloseButton
        return frame.Left and frame.Middle and frame.Right and kinds.button or nil -- UIPanelButtonTemplate
    end
    if frame.GetThumb and frame.Track then return kinds.trimBar end -- MinimalScrollBar
    if frame.NineSlice and frame.Inset then return kinds.portrait end -- ButtonFrameTemplate
    return nil
end

-- How each kind is painted.
local painters = {
    ---@param frame Frame
    [kinds.bar] = function(frame)
        local bar = frame --[[@as StatusBar]]
        bars[bar] = true
        paintBar(bar)
    end,
    [kinds.button] = skinButton,
    [kinds.checkBox] = function(frame)
        S:HandleCheckBox(frame)
    end,
    [kinds.close] = function(frame)
        S:HandleCloseButton(frame)
    end,
    [kinds.editBox] = function(frame)
        S:HandleEditBox(frame)
    end,
    [kinds.panel] = skinPanel,
    [kinds.portrait] = skinPortrait,
    [kinds.scrollBar] = function(frame)
        S:HandleScrollBar(frame)
    end,
    [kinds.slider] = function(frame)
        S:HandleSliderFrame(frame)
    end,
    [kinds.trimBar] = function(frame)
        S:HandleTrimScrollBar(frame)
    end,
} ---@type table<string, fun(frame: Frame, window: boolean)>

-- The kinds that can hold other parts of the journal's.
local holders = { [kinds.panel] = true, [kinds.portrait] = true } ---@type table<string, boolean>

---Paints a frame by its kind, and watches what is in it when it can hold other parts.
---@param frame Frame
---@param window boolean a window or menu, not a panel in one
local function skin(frame, window)
    local kind = Skin.Kind(frame)
    if kind then painters[kind](frame, window) end
    if frame:IsObjectType("Button") then
        local highlight = (frame --[[@as Button]]):GetHighlightTexture()
        if highlight and highlight:GetTexture() == titleHighlight:GetTexture() then
            highlight:SetColorTexture(1, 1, 1, 0.1)
        end
    end
    if not kind or holders[kind] then ns.Watch.Add(frame, Skin.Part) end
end

---A window or menu by itself.
---@param frame Frame
function Skin.Window(frame)
    skin(frame, true)
end

---A frame in another. Menus are children of the window they open over, but on a strata of their own.
---ElvUI's own additions to a frame are left alone: they have a backdrop too.
---@param frame Frame
---@param parent Frame
function Skin.Part(frame, parent)
    if frame == parent.shadow or frame == parent.iborder or frame == parent.oborder then return end
    skin(frame, frame:GetFrameStrata() ~= parent:GetFrameStrata())
end

---Paints everything again that follows ElvUI's media or a setting.
function Skin.Refresh()
    for frame, panel in pairs(panels) do
        -- A frame whose backdrop the journal took away keeps none.
        if frame.backdropInfo then paintPanel(frame, panel) end
    end
    for bar in pairs(bars) do
        paintBar(bar)
    end
    for _, overlay in pairs(overlays) do
        paintOverlay(overlay)
    end
end
