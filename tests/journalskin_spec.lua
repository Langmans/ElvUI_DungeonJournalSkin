-- The plugin on the test client (tests/wow.lua): the journal's frames found and painted in ElvUI's
-- look however late they are made, its colours translated, the quest pages, fonts and shadows, and
-- the options page.

---@param c table an ElvUI colour
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

---A client with the journal built and found.
---@param opts TestClientOptions?
---@return table client, table frame
local function withJournal(opts)
    local client = NewClient(opts)
    local frame = client:BuildJournal()
    client:Tick()
    return client, frame
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("does nothing without the journal", function()
        local client = NewClient({ journal = false })
        client:BuildJournal()
        client:Tick()
        client.E:UpdateMedia()
        assert.is_nil(client.frame.template)
    end)
end)

describe("the watch", function()
    it("looks only now and then", function()
        local client = NewClient()
        local frame = client:BuildJournal()
        client:Tick(0.01)
        assert.is_nil(frame.template)
        client:Tick()
        assert.are.equal("Transparent", frame.template)
    end)

    it("paints what the journal gets later, once, and not while it is hidden", function()
        local client, frame = withJournal()
        frame:Hide()
        local row = client:Row()
        client:Tick()
        assert.is_nil(row.template)
        frame:Show()
        client:Tick()
        client:Tick()
        assert.are.equal("Default", row.template)
        assert.are.equal(1, row.templated)
    end)

    it("finds the popups that are only in the journal's namespace", function()
        local client = NewClient()
        local strip = client.Brown(CreateFrame("Frame", nil, UIParent))
        client:Tick()
        assert.is_nil(strip.template)
        client.FDJ.setStrip = strip
        client:Tick()
        assert.are.equal("Transparent", strip.template)
    end)

    it("leaves forbidden frames alone", function()
        local client, frame = withJournal()
        local forbidden = client.Brown(CreateFrame("Frame", nil, frame))
        forbidden.forbidden = true
        client:Tick()
        assert.is_nil(forbidden.template)
    end)
end)

describe("the parts", function()
    it("get ElvUI's own handlers", function()
        local client, frame = withJournal()
        local page = CreateFrame("Frame", nil, frame)
        local made = {
            HandleButton = CreateFrame("Button", nil, page, "UIPanelButtonTemplate"),
            HandleCloseButton = CreateFrame("Button", nil, page, "UIPanelCloseButton"),
            HandleCheckBox = CreateFrame("CheckButton", nil, page),
            HandleEditBox = CreateFrame("EditBox", nil, page, "InputBoxTemplate"),
            HandleTrimScrollBar = CreateFrame("EventFrame", nil, page, "MinimalScrollBar"),
            HandleSliderFrame = client.Brown(CreateFrame("Slider", nil, page)),
        }
        local plainEdit, plainButton = CreateFrame("EditBox", nil, page), CreateFrame("Button", nil, page)
        client:Tick()
        for handler, part in pairs(made) do
            assert.are.equal(handler, part.handled)
        end
        assert.are.equal("HandleScrollBar", frame.lootScroll.ScrollBar.handled)
        assert.is_nil(plainEdit.handled)
        assert.is_nil(plainEdit.template)
        assert.is_nil(plainButton.template)
        assert.are.equal("Default", frame.searchEditBox.template)
    end)

    it("get ElvUI's bar texture in the colour the journal gave them", function()
        local client, frame = withJournal()
        local bar = CreateFrame("StatusBar", nil, frame)
        bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
        bar:SetStatusBarColor(0.95, 0.72, 0.20, 1)
        client:Tick()
        assert.are.equal(client.E.media.normTex, bar.file)
        assert.are.same({ 0.95, 0.72, 0.20, 1 }, bar.barColor)
        client.E.media.normTex = "Interface\\ElvUI\\Other"
        client.E:UpdateMedia()
        assert.are.equal("Interface\\ElvUI\\Other", bar.file)
        assert.are.same({ 0.95, 0.72, 0.20, 1 }, bar.barColor)
    end)

    it("light up flat instead of with the quest log's blue glow", function()
        local client = withJournal()
        local row, round = client:Row(), client:Row()
        round:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")
        client:Tick()
        assert.is_table(row.highlight.color)
        assert.is_nil(round.highlight.color)
    end)
end)

describe("the journal's colours", function()
    local client, media, row

    before_each(function()
        client = withJournal()
        media = client.E.media
        row = client:Row()
        client:Tick()
    end)

    it("become ElvUI's where they are only brown or grey", function()
        assert.are.same(rgba(media.backdropcolor), row.backdropColor)
        assert.are.same(rgba(media.bordercolor), row.borderColor)
        row:SetBackdropColor(0.17, 0.11, 0.06, 0.94)
        row:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)
        assert.are.same(rgba(media.backdropcolor), row.backdropColor)
        assert.are.same(rgba(media.bordercolor), row.borderColor)
        row:SetBackdropBorderColor(1, 1, 1, 1)
        assert.are.same(rgba(media.bordercolor), row.borderColor)
    end)

    it("become ElvUI's value colour on a button that is picked or under the pointer", function()
        row:SetBackdropColor(0.30, 0.22, 0.10, 1)
        row:SetBackdropBorderColor(1.00, 0.82, 0.27, 1)
        assert.are.same(rgba(media.rgbvaluecolor), row.borderColor)
        local r, g, b = unpack(row.backdropColor)
        assert.is_true(b > g and g > r and b < media.rgbvaluecolor.b)
        row:SetBackdropColor(0.12, 0.10, 0.08, 0.95)
        assert.are.same(rgba(media.backdropcolor), row.backdropColor)
    end)

    it("stay where they say something: an item's quality, a faction, done", function()
        for _, color in ipairs({
            { 0.64, 0.21, 0.93, 1 },
            { 0, 0.44, 0.87, 1 },
            { 0.12, 1, 0, 1 },
            { 1, 0.5, 0, 1 },
            { 0.85, 0.25, 0.20, 1 },
        }) do
            row:SetBackdropBorderColor(unpack(color))
            assert.are.same(color, row.borderColor)
        end
        row:SetBackdropColor(0.07, 0.40, 0.19, 1)
        assert.are.same({ 0.07, 0.40, 0.19, 1 }, row.backdropColor)
    end)

    it("stay as faint as they were for a glow, and for a border that is not there", function()
        row:SetBackdropColor(1.00, 0.78, 0.08, 0.12)
        row:SetBackdropBorderColor(0, 0, 0, 0)
        assert.are.same({ 1.00, 0.78, 0.08, 0.12 }, row.backdropColor)
        assert.are.same({ 0, 0, 0, 0 }, row.borderColor)
    end)

    it("never light up a panel, only its buttons", function()
        local panel = client.frame.contentPanel
        panel:SetBackdropColor(0.60, 0.51, 0.36, 1)
        assert.are.same(rgba(media.backdropfadecolor, 0.8), panel.backdropColor)
    end)

    it("do not light up a button that was never coloured", function()
        local plain = CreateFrame("Button", nil, client.frame)
        plain:SetBackdrop({ edgeSize = 12 })
        plain:SetBackdropColor(1, 1, 1, 1)
        local bare = CreateFrame("Button", nil, client.frame)
        bare:SetBackdrop({ edgeSize = 12 })
        client:Tick()
        assert.are.same(rgba(media.backdropcolor), plain.backdropColor)
        assert.are.same(rgba(media.backdropcolor), bare.backdropColor)
    end)

    it("are kept when the journal gives a frame its backdrop again, or takes it away", function()
        row:SetBackdropBorderColor(0, 0.44, 0.87, 1)
        client.Brown(row, nil, { 0, 0.44, 0.87, 1 })
        assert.are.equal(media.blankTex, row.backdropInfo.edgeFile)
        assert.are.same({ 0, 0.44, 0.87, 1 }, row.borderColor)
        row:SetBackdrop(nil)
        assert.is_nil(row.backdropInfo)
        client.E:UpdateMedia()
        assert.is_nil(row.backdropInfo)
    end)

    it("follow ElvUI's media, but not a new font", function()
        row:SetBackdropBorderColor(1.00, 0.82, 0.27, 1)
        media.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        client.E:UpdateMedia("font")
        assert.are.same({ 0.2, 0.6, 1, 1 }, row.borderColor)
        client.E:UpdateMedia()
        assert.are.same({ 1, 0.5, 0, 1 }, row.borderColor)
    end)

    it("are left to the plugin by ElvUI's own updates", function()
        assert.is_true(row.ignoreUpdates)
    end)
end)

describe("the themes", function()
    it("are one neutral theme for every dungeon, also after dark mode put its own back", function()
        local client = NewClient()
        local themes = client.FDJ.THEMES
        local hall, dalaran = themes["Hall of Thanes"], themes["City of Dalaran"]
        assert.are.same(hall.border, dalaran.border)
        assert.are.same(hall.rowSelected, dalaran.rowSelected)
        client.FDJ.DarkModeThemes()
        assert.are.same(hall.border, dalaran.border)
    end)

    it("still tell a picked row from the others", function()
        local client = withJournal()
        local row, theme = client:Row(), client.FDJ.THEMES["Hall of Thanes"]
        client:Tick()
        row:SetBackdropColor(unpack(theme.rowSelected))
        assert.are_not.same(rgba(client.E.media.backdropcolor), row.backdropColor)
        row:SetBackdropColor(unpack(theme.row))
        assert.are.same(rgba(client.E.media.backdropcolor), row.backdropColor)
    end)
end)

describe("the pages", function()
    it("lose their parchment and the strip over the top", function()
        local _, frame = withJournal()
        assert.is_false(frame.homeParchment.shown)
        assert.is_false(frame.topStrip.shown)
        assert.are.equal(0, frame.routeParchment.alpha)
    end)

    it("are dark for quests too, with the journal's own dark mode for the ink", function()
        local client, frame = withJournal()
        assert.is_true(client.FDJ.IsDarkMode())
        assert.is_false(frame.questParchment.shown)
        assert.is_false(frame.questInsetEdges[1].shown)
    end)

    it("keep the quest parchment when that is asked for", function()
        local client, frame = withJournal({ db = { darkQuests = false } })
        assert.is_false(client.FDJ.IsDarkMode())
        assert.is_true(frame.questParchment.shown)
        assert.is_true(frame.questInsetEdges[1].shown)
        assert.is_false(frame.homeParchment.shown)
    end)
end)

describe("a button that is on", function()
    it("is lit while the journal locks its highlight", function()
        local client, frame = withJournal()
        local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        client:Tick()
        local lit = button.regions[#button.regions]
        assert.is_false(lit.shown)
        button:LockHighlight()
        assert.is_true(lit.shown)
        button:UnlockHighlight()
        assert.is_false(lit.shown)
    end)

    it("is lit as the tab of the page that shows, not as one that cannot be picked", function()
        local _, frame = withJournal()
        local tab = frame.bossesTab
        local lit = tab.regions[#tab.regions]
        tab:Disable()
        tab:SetAlpha(1)
        assert.is_true(lit.shown)
        tab:SetAlpha(0.55)
        assert.is_false(lit.shown)
        tab:Enable()
        tab:SetAlpha(0.95)
        assert.is_false(lit.shown)
    end)

    it("is lit in ElvUI's new colour after a change of media", function()
        local client, frame = withJournal()
        local lit = frame.bossesTab.regions[#frame.bossesTab.regions]
        client.E.media.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        client.E:UpdateMedia()
        assert.are.equal(1, lit.color[1])
    end)
end)

describe("the windows", function()
    it("lose the art of the options window", function()
        local client = NewClient()
        local panel = client:BuildSettings()
        client:Tick()
        assert.are.equal("Transparent", panel.template)
        assert.are.equal(0, panel.bar.alpha)
        assert.is_false(panel.fdjNine.shown)
    end)

    it("keep the pieces of the backdrop itself", function()
        local client = NewClient()
        local panel, frame = client:BuildSettings(), client:BuildJournal()
        client:Tick()
        assert.are.equal(1, panel.Center.alpha)
        assert.are.equal(1, frame.routePanel.Center.alpha)
    end)

    it("get by without the game's border copied on the options window", function()
        local client = NewClient()
        local panel = client:BuildSettings()
        panel.fdjNine = nil
        client:Tick()
        assert.are.equal(0, panel.bar.alpha)
    end)

    it("lose Blizzard's window art on the run log, not the run's own picture", function()
        local client = NewClient()
        local log = CreateFrame("Frame", "ForeverDungeonJournalRunLog", UIParent, "ButtonFrameTemplate")
        local art = log.Inset:CreateTexture()
        client:Tick()
        assert.are.equal("Transparent", log.template)
        assert.are.equal(0, log.Bg.alpha)
        assert.are.equal(0, log.NineSlice.regions[1].alpha)
        assert.are.equal(0, log.Inset.Bg.alpha)
        assert.are.equal(0, log.Inset.NineSlice.regions[1].alpha)
        assert.are.equal(0, log.PortraitContainer.alpha)
        assert.are.equal(1, art.alpha)
        assert.are.equal("HandleCloseButton", log.CloseButton.handled)
    end)

    it("are opaque, as are the menus over them, until the setting says otherwise", function()
        local client, frame = withJournal()
        local fade = client.E.media.backdropfadecolor
        assert.are.same(rgba(fade, 1), frame.backdropColor)
        assert.are.same(rgba(fade, 1), frame.languageMenu.backdropColor)
        assert.are.same(rgba(fade, fade.a), frame.homePanel.backdropColor)
        client:Set("opaque", false)
        assert.are.same(rgba(fade, fade.a), frame.backdropColor)
        assert.are.same(rgba(fade, fade.a), frame.languageMenu.backdropColor)
    end)
end)

describe("the fonts", function()
    it("are ElvUI's in the alphabets it can write, at the journal's sizes", function()
        local client = NewClient()
        local members = client.FDJ.OwnFontObjects.GameFontNormal.members
        assert.are.same({ client.E.media.normFont, 12, "OUTLINE" }, { members.roman:GetFont() })
        assert.are.equal(client.E.media.normFont, members.russian.file)
        assert.are.equal("Fonts\\FRIZQT__.TTF", members.korean.file)
    end)

    it("follow ElvUI's font", function()
        local client = NewClient()
        client.E.media.normFont = "Interface\\ElvUI\\Other.ttf"
        client.E:UpdateMedia()
        assert.are.equal("Interface\\ElvUI\\Other.ttf", client.FDJ.OwnFontObjects.GameFontNormal.members.roman.file)
    end)

    it("stay the journal's with the setting off", function()
        local client = NewClient({ db = { font = false } })
        assert.are.equal("Fonts\\FRIZQT__.TTF", client.FDJ.OwnFontObjects.GameFontNormal.members.roman.file)
    end)
end)

describe("the shadows", function()
    it("are Eltruism's or WindTools' round the windows and menus, not the panels in them", function()
        local _, frame = withJournal({ eltruism = true })
        assert.are.equal(4, frame.shadow.length)
        assert.is_true(frame.languageMenu.shadow.colored)
        assert.is_nil(frame.homePanel.shadow)
        assert.is_true(select(2, withJournal({ windtools = true })).shadow.wind)
    end)

    it("are not painted as a panel themselves", function()
        local client, frame = withJournal({ eltruism = true })
        client:Tick()
        assert.is_nil(frame.shadow.template)
    end)

    it("are not there while that addon's are off, nor without it", function()
        for _, opts in ipairs({
            { eltruism = false },
            { windtools = false },
            { windtools = true, windtoolsShadow = false },
            {},
        }) do
            assert.is_nil(select(2, withJournal(opts)).shadow)
        end
    end)

    it("hide and show with the shadow switch", function()
        local client, frame = withJournal({ eltruism = true })
        client:Set("shadow", false)
        assert.is_false(frame.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(frame.shadow.shown)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        assert.is_true(NewClient():LoadOptions().args.shadow.disabled())
        assert.is_false(NewClient({ windtools = true }):LoadOptions().args.shadow.disabled())
    end)

    it("asks for a reload after the quest pages' and the fonts' switch, not after the others", function()
        local client = NewClient()
        client:Set("opaque", false)
        assert.is_false(client.E.db.ElvUI_DungeonJournalSkin.opaque)
        assert.is_nil(client.E.ShowPopup)
        client:Set("darkQuests", false)
        assert.is_false(client:LoadOptions().get({ "darkQuests" }))
        assert.is_true(client.E.ShowPopup)
    end)
end)
