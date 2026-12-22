-- A simulated client for the plugin. ElvUI: E with its media and profile, SetTemplate and
-- CreateShadow as Toolkit.lua has them, the Skins module's handlers (each marks the frame with its
-- name), LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and WindTools: their shadow
-- settings and makers. Dungeon Journal 3.0.7: its namespace with themes, dark mode and fonts, and
-- the frames the skin looks for, built as its own code builds them, empty of what they show.
-- NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_DungeonJournalSkin
---@field journal boolean? Dungeon Journal is loaded, default on
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on

local TITLE_HIGHLIGHT = "Interface\\QuestFrame\\UI-QuestTitleHighlight"

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- The journal's global frames made so far, taken away again for every client.
local globals = {}

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_DungeonJournalSkin"
    local client = { modules = {}, ns = {}, NAME = name }
    for global in pairs(globals) do
        _G[global] = nil
    end
    globals = {}

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A region: a texture with its file, colour, alpha and whether it shows, or a font string.
    ---@param kind string
    ---@param parent table
    ---@param layer string?
    ---@return table
    local function Region(kind, parent, layer)
        local r = { kind = kind, parent = parent, layer = layer or "ARTWORK", shown = true, alpha = 1 }
        function r:IsObjectType(objectType)
            return self.kind == objectType
        end
        function r:GetDrawLayer()
            return self.layer
        end
        function r:SetAlpha(a)
            self.alpha = a
        end
        function r:Show()
            self.shown = true
        end
        function r:Hide()
            self.shown = false
        end
        function r:SetShown(shown)
            self.shown = shown and true or false
        end
        function r:SetAllPoints() end
        function r:SetTexture(file)
            self.file, self.color = file, nil
        end
        function r:GetTexture()
            return self.file
        end
        function r:SetColorTexture(...)
            self.file, self.color = nil, { ... }
        end
        return r
    end

    ---Backdrop.lua's mixin, which keeps its pieces as textures of the frame itself; one will do here.
    ---@param f table
    local function Backdrop(f)
        function f:SetBackdrop(info)
            self.backdropInfo = info
            self.Center = self.Center or self:CreateTexture(nil, "BACKGROUND")
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropColor()
            if self.backdropColor then return unpack(self.backdropColor) end
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:GetBackdropBorderColor()
            if self.borderColor then return unpack(self.borderColor) end
        end
    end

    ---A frame as the client makes one, with the backdrop API on every frame but Blizzard's window
    ---(CreateFrame takes it off), ElvUI's toolkit, and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f = { kind = kind or "Frame", children = {}, regions = {}, scripts = {}, shown = true, alpha = 1 }
        f.parent, f.enabled = parent, true
        f.strata = parent and parent.strata or "MEDIUM"
        if parent then parent.children[#parent.children + 1] = f end
        if frameName then
            _G[frameName] = f
            globals[frameName] = true
        end
        function f:IsObjectType(objectType)
            return self.kind == objectType or (objectType == "Button" and self.kind == "CheckButton")
        end
        function f:IsForbidden()
            return self.forbidden == true
        end
        function f:GetFrameStrata()
            return self.strata
        end
        function f:SetFrameStrata(strata)
            self.strata = strata
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetNumChildren()
            return #self.children
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer)
            local t = Region("Texture", self, layer)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:CreateFontString(_, layer)
            local fs = Region("FontString", self, layer)
            self.regions[#self.regions + 1] = fs
            return fs
        end
        function f:SetAlpha(alpha)
            self.alpha = alpha
        end
        function f:GetAlpha()
            return self.alpha
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:IsVisible()
            return self.shown and (self.parent == nil or self.parent:IsVisible())
        end
        function f:Enable()
            self.enabled = true
        end
        function f:Disable()
            self.enabled = false
        end
        function f:IsEnabled()
            return self.enabled
        end
        function f:LockHighlight() end
        function f:UnlockHighlight() end
        function f:SetHighlightTexture(file)
            self.highlight = self.highlight or Region("Texture", self, "HIGHLIGHT")
            self.highlight:SetTexture(file)
        end
        function f:GetHighlightTexture()
            return self.highlight
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        Backdrop(f)
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow:SetBackdrop({ edgeSize = size })
            self.shadow.length = size
        end
        if kind == "StatusBar" then
            function f:SetStatusBarTexture(file)
                self.file, self.barColor = file, { 1, 1, 1, 1 }
            end
            function f:SetStatusBarColor(...)
                self.barColor = { ... }
            end
            function f:GetStatusBarColor()
                return unpack(self.barColor)
            end
        end
        return f
    end

    UIParent = Frame("Frame")
    function CreateFrame(kind, frameName, parent, template)
        local f = Frame(kind, parent, frameName)
        if template == "UIPanelButtonTemplate" or template == "InputBoxTemplate" then
            f.Left, f.Middle, f.Right = f:CreateTexture(), f:CreateTexture(), f:CreateTexture()
        elseif template == "UIPanelCloseButton" then
            function f:NarrationGetName() end
        elseif template == "UIPanelScrollFrameTemplate" then
            f.ScrollBar = Frame("Slider", f)
            f.ScrollBar.ScrollUpButton = Frame("Button", f.ScrollBar)
        elseif template == "MinimalScrollBar" then
            f.Track = Frame("Frame", f)
            function f:GetThumb() end
        elseif template == "ButtonFrameTemplate" then
            f.SetBackdrop, f.SetBackdropColor, f.SetBackdropBorderColor = nil, nil, nil
            f.GetBackdropColor, f.GetBackdropBorderColor = nil, nil
            f.NineSlice, f.Bg = Frame("Frame", f), f:CreateTexture(nil, "BACKGROUND")
            f.NineSlice:CreateTexture()
            f.PortraitContainer, f.Inset = Frame("Frame", f), Frame("Frame", f)
            f.Inset.NineSlice, f.Inset.Bg = Frame("Frame", f.Inset), f.Inset:CreateTexture(nil, "BACKGROUND")
            f.Inset.NineSlice:CreateTexture()
            f.CloseButton = CreateFrame("Button", nil, f, "UIPanelCloseButton")
        end
        return f
    end

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = {}
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- The libraries in Libs/ register themselves, as with the real LibStub.
    LibStub = setmetatable({}, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })
    function LibStub:NewLibrary(libName)
        libs[libName] = {}
        return libs[libName]
    end

    -- ElvUI: the engine, its profile defaults (P) and media.
    local E = { Libs = { ACH = ACH }, Options = { args = {} }, private = {} }
    local P = {}
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.2, g = 0.6, b = 1 },
        blankTex = "Interface\\ElvUI\\Blank",
        normTex = "Interface\\ElvUI\\Norm",
        normFont = "Interface\\ElvUI\\Font.ttf",
    }
    client.E = E

    ---Toolkit.lua's SetTemplate: the backdrop API on a frame without it, ElvUI's blank backdrop, its
    ---colours (the faded one for "Transparent"), the border colour.
    function E:SetTemplate(frame, template, _, ignoreUpdates)
        if not frame.SetBackdrop then Backdrop(frame) end
        frame.template, frame.ignoreUpdates = template or "Default", ignoreUpdates
        frame.templated = (frame.templated or 0) + 1
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        frame:SetBackdropColor(c.r, c.g, c.b, template == "Transparent" and c.a or 1)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
    end
    function E:UpdateMedia(_) end

    -- Skins.lua's handlers: each adds its name to the frame's list.
    local S = {}
    for _, handler in ipairs({
        "HandleButton",
        "HandleCloseButton",
        "HandleEditBox",
        "HandleCheckBox",
        "HandleScrollBar",
        "HandleTrimScrollBar",
        "HandleSliderFrame",
    }) do
        S[handler] = function(_, frame)
            frame.handled = (frame.handled and frame.handled .. " " or "") .. handler
        end
    end
    function E:GetModule(moduleName)
        return ({ Skins = S })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    ElvUI = { E, {}, {}, P, {} }

    ---The journal's SetBackdrop: its flat backdrop and tooltip border.
    ---@param f table
    ---@param bg number[]?
    ---@param border number[]?
    ---@return table f
    local function Brown(f, bg, border)
        f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border" })
        f:SetBackdropColor(unpack(bg or { 0.12, 0.115, 0.105, 0.98 }))
        f:SetBackdropBorderColor(unpack(border or { 0.48, 0.40, 0.27, 1 }))
        return f
    end
    client.Brown = Brown

    ---A font object of the journal (Fonts.lua's Make): a family with a member for each alphabet.
    ---@return table
    local function Font()
        local members = {}
        for _, alphabet in ipairs({ "roman", "russian", "korean" }) do
            local member = { file = "Fonts\\FRIZQT__.TTF", size = 12, flags = "OUTLINE" }
            function member:GetFont()
                return self.file, self.size, self.flags
            end
            function member:SetFont(file, size, flags)
                self.file, self.size, self.flags = file, size, flags
            end
            members[alphabet] = member
        end
        return {
            members = members,
            GetFontObjectForAlphabet = function(_, alphabet)
                return members[alphabet]
            end,
        }
    end

    -- The journal's namespace: ThemeData.lua, Fonts.lua and DarkMode.lua.
    _G.ForeverDungeonJournal_NS = nil
    if opts.journal ~= false then
        local FDJ = {
            THEMES = {
                ["Hall of Thanes"] = {
                    row = { 0.14, 0.09, 0.045, 0.92 },
                    rowSelected = { 0.36, 0.22, 0.08, 0.95 },
                    border = { 0.52, 0.36, 0.16, 1 },
                    title = { 1.00, 0.80, 0.34 },
                },
                ["City of Dalaran"] = { row = { 0.10, 0.055, 0.16, 0.92 }, border = { 0.58, 0.40, 0.86, 1 } },
            },
            OwnFontObjects = { GameFontNormal = Font() },
        }
        function FDJ.IsDarkMode()
            return false
        end
        ---Dark mode being turned off: each theme gets its first colours back.
        function FDJ.DarkModeThemes()
            FDJ.THEMES["City of Dalaran"].border = { 0.58, 0.40, 0.86, 1 }
        end
        client.FDJ = FDJ
        _G.ForeverDungeonJournal_NS = FDJ
    end

    ---The journal itself (Journal.lua's CreateMainFrame), as far as the skin touches it.
    ---@return table frame
    function client:BuildJournal()
        local frame = Brown(CreateFrame("Frame", "ForeverDungeonJournalFrame", UIParent))
        frame:SetFrameStrata("DIALOG")
        for _, key in ipairs({ "topStrip", "topStripLine", "topStripBottomLine" }) do
            frame[key] = frame:CreateTexture()
        end
        frame.searchEditBox = Brown(CreateFrame("EditBox", nil, frame))
        frame.languageMenu = Brown(CreateFrame("Frame", nil, frame))
        frame.languageMenu:SetFrameStrata("TOOLTIP")
        frame.homePanel = Brown(CreateFrame("Frame", nil, frame))
        frame.homeParchment = frame.homePanel:CreateTexture()
        frame.contentPanel = Brown(CreateFrame("Frame", nil, frame))
        for _, key in ipairs({ "bossesTab", "questsTab", "mapTab", "dungeonRouteButton" }) do
            frame[key] = CreateFrame("Button", nil, frame.contentPanel, "UIPanelButtonTemplate")
        end
        frame.lootScroll = CreateFrame("ScrollFrame", nil, frame.contentPanel, "UIPanelScrollFrameTemplate")
        frame.lootContent = CreateFrame("Frame", nil, frame.lootScroll)
        frame.questTextInset = Brown(CreateFrame("Frame", nil, frame.contentPanel), { 0.70, 0.58, 0.39, 1 })
        frame.questParchment = frame.questTextInset:CreateTexture()
        frame.questInsetEdges = { frame.questTextInset:CreateTexture() }
        frame.routePanel = Brown(CreateFrame("Frame", nil, frame.contentPanel))
        frame.routeParchment = frame.routePanel:CreateTexture(nil, "BACKGROUND")
        frame.routeParchment:SetTexture("Interface\\QuestFrame\\QuestBG")
        self.frame = frame
        return frame
    end

    ---A row of the journal's lists (MakeLootRow, MakeBossButton).
    ---@return table row
    function client:Row()
        local row = Brown(CreateFrame("Button", nil, self.frame.lootContent))
        row:SetHighlightTexture(TITLE_HIGHLIGHT)
        return row
    end

    ---The options window (SettingsPanel.lua's CreatePanel): the game's window border copied onto a
    ---frame in it, and its own lines.
    ---@return table panel
    function client:BuildSettings()
        local panel = Brown(CreateFrame("Frame", "ForeverDungeonJournalSettings", UIParent))
        panel.bar = panel:CreateTexture()
        panel.fdjNine = CreateFrame("Frame", nil, panel)
        return panel
    end

    -- The plugin's files, then login: ElvUI reads the profile, defaults included.
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end
    E.db = copy(P)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its skin settings and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
        }
        _G.WindTools = { W }
    end
    -- Eltruism: its shadow settings and ShadowColor.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Lets time pass: the OnUpdate of every frame on UIParent that shows.
    ---@param elapsed number? default 1 second
    function client:Tick(elapsed)
        for _, frame in ipairs({ UIParent:GetChildren() }) do
            local update = frame.scripts.OnUpdate
            if update and frame:IsVisible() then update(frame, elapsed or 1) end
        end
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        local page = self:LoadOptions();
        (page.args[key].set or page.set)({ key }, value)
    end
    return client
end
