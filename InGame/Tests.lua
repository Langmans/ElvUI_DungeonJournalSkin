--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's handlers and colours, the parts of
-- Blizzard's templates Skin.Kind knows them by, how backdrops and fonts answer, and the journal's
-- fields the plugin uses. The packager drops what is between the debug markers.
-- tests/ingame_spec.lua runs the same tests on the test client.

local NAME, ns = ... ---@type string, DungeonJournalSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")
local Kind, kinds = ns.Skin.Kind, ns.Skin.kinds

---A hidden frame on a template.
---@param objectType string
---@param template string?
---@return Frame
local function make(objectType, template)
    local frame = CreateFrame(objectType --[[@as "Frame"]], nil, UIParent, template)
    frame:Hide()
    return frame
end

---@param expected number
---@param actual number?
local function isNear(expected, actual)
    IsTrue(actual ~= nil and math.abs(expected - actual) < 0.01)
end

function Tests:ElvUIHasTheHandlersAndColoursUsed()
    local S = E:GetModule("Skins") --[[@as table<string, function>]]
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleEditBox",
        "HandleCheckBox",
        "HandleScrollBar",
        "HandleTrimScrollBar",
        "HandleSliderFrame",
    }) do
        AreEqual("function", type(S[handler]))
    end
    for _, color in ipairs({ "backdropcolor", "backdropfadecolor", "bordercolor", "rgbvaluecolor" }) do
        AreEqual("number", type(E.media[color].r))
    end
    AreEqual("string", type(E.media.normFont))
end

function Tests:BlizzardsPartsAreKnown()
    AreEqual(kinds.button, Kind(make("Button", "UIPanelButtonTemplate")))
    AreEqual(kinds.close, Kind(make("Button", "UIPanelCloseButton")))
    AreEqual(kinds.checkBox, Kind(make("CheckButton")))
    AreEqual(nil, Kind(make("Button")))
    AreEqual(kinds.editBox, Kind(make("EditBox", "InputBoxTemplate")))
    AreEqual(kinds.trimBar, Kind(make("EventFrame", "MinimalScrollBar")))
    AreEqual(kinds.slider, Kind(make("Slider")))
    AreEqual(kinds.portrait, Kind(make("Frame", "ButtonFrameTemplate")))
    local scroll = make("ScrollFrame", "UIPanelScrollFrameTemplate") --[[@as DungeonJournalSkinScrollFrame]]
    AreEqual(kinds.scrollBar, Kind(scroll.ScrollBar))
end

-- The journal's gold border and lit back on a button become ElvUI's value colour.
function Tests:ABackdropAnswersWithTheTranslatedColours()
    local button = make("Button", "BackdropTemplate")
    button:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = 1,
    })
    AreEqual(kinds.panel, Kind(button))
    ns.Skin.Window(button)
    button:SetBackdropBorderColor(1.00, 0.82, 0.27, 1)
    button:SetBackdropColor(0.12, 0.10, 0.08, 0.95)
    isNear(E.media.rgbvaluecolor.r, (button:GetBackdropBorderColor()))
    isNear(E.media.backdropcolor.r, (button:GetBackdropColor()))
    button:SetBackdropBorderColor(0, 0.44, 0.87, 1)
    isNear(0.87, (select(3, button:GetBackdropBorderColor())))
end

-- Blizzard's window with a portrait has no backdrop of its own: ElvUI gives it one.
function Tests:AWindowWithAPortraitGetsABackdrop()
    local window = make("Frame", "ButtonFrameTemplate")
    AreEqual(nil, window.backdropInfo)
    ns.Skin.Window(window)
    IsTrue(window.backdropInfo ~= nil)
end

function Tests:TheJournalHasWhatThePluginUses()
    local FDJ = ns.FDJ
    if not FDJ then return end
    AreEqual("function", type(FDJ.IsDarkMode))
    AreEqual("function", type(FDJ.DarkModeThemes))
    AreEqual("table", type(FDJ.THEMES))
    IsTrue(next(FDJ.OwnFontObjects) ~= nil)
end

function Tests:TheJournalsFontsAreElvUIs()
    if not (ns.FDJ and ns.db().font) then return end
    local font = ns.FDJ.OwnFontObjects.GameFontNormal:GetFontObjectForAlphabet("roman")
    AreEqual(E.media.normFont:lower(), (font:GetFont()):lower())
end
--@end-debug@
