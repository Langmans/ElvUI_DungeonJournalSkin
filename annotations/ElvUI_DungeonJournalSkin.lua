---@meta
-- Editor-only types: the parts of ElvUI, Eltruism, WindTools and Dungeon Journal the plugin touches,
-- as their own code defines them, and the plugin's own tables. Not in the .toc, not in releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field backdropcolor ElvUIColor
---@field backdropfadecolor ElvUIColor
---@field bordercolor ElvUIColor
---@field rgbvaluecolor ElvUIColor
---@field normTex string the status bar texture
---@field normFont string the font file

---@class ElvUIEngine
---@field media ElvUIMedia
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field ShowPopup? boolean ElvUI asks for a reload when its options close
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): DungeonJournalSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class DungeonJournalSkinModule
---@field GetName fun(self: DungeonJournalSkinModule): string
---@field SecureHook fun(self: DungeonJournalSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): the handlers the plugin uses.
---@class ElvUISkins
---@field HandleButton fun(self: ElvUISkins, button: Frame, strip: boolean?)
---@field HandleCheckBox fun(self: ElvUISkins, checkBox: Frame)
---@field HandleCloseButton fun(self: ElvUISkins, button: Frame)
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleScrollBar fun(self: ElvUISkins, scrollBar: Frame)
---@field HandleSliderFrame fun(self: ElvUISkins, slider: Frame)
---@field HandleTrimScrollBar fun(self: ElvUISkins, scrollBar: Frame)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?, hidden: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds the first few to every frame; the rest is BackdropTemplate's, and the fields
---Blizzard's templates give the frames the plugin knows them by.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?, glossTex: (boolean|string)?, ignoreUpdates: boolean?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field shadow? Frame the shadow CreateShadow made
---@field iborder? Frame ElvUI's inner border, without its pixel mode
---@field oborder? Frame ElvUI's outer border, without its pixel mode
---@field backdropInfo? table BackdropTemplate's, while it has a backdrop
---@field SetBackdrop fun(self: Frame, info: table?)
---@field GetBackdropColor fun(self: Frame): number?, number?, number?, number?
---@field SetBackdropColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field GetBackdropBorderColor fun(self: Frame): number?, number?, number?, number?
---@field SetBackdropBorderColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field Left? Texture UIPanelButtonTemplate's and InputBoxTemplate's
---@field Middle? Texture
---@field Right? Texture
---@field NarrationGetName? function UIPanelCloseButton's narration mixin
---@field GetThumb? fun(self: Frame): Frame MinimalScrollBar's
---@field Track? Frame MinimalScrollBar's
---@field ScrollUpButton? Frame UIPanelScrollBarTemplate's
---@field NineSlice? Frame the border of Blizzard's own windows
---@field Inset? Frame ButtonFrameTemplate's
---@field Bg? Texture ButtonFrameTemplate's
---@field TopTileStreaks? Texture ButtonFrameTemplate's
---@field PortraitContainer? Frame ButtonFrameTemplate's
---@field IsEnabled fun(self: Frame): boolean a button's

---A UIPanelScrollFrameTemplate frame, in the in-game tests.
---@class DungeonJournalSkinScrollFrame : Frame
---@field ScrollBar Frame

---Dungeon Journal's namespace, which it keeps in a global.
---@class DungeonJournalNamespace
---@field THEMES table<string, table<string, number[]>> the colours, by dungeon
---@field OwnFontObjects table<string, Font> its font objects, by the Blizzard font they copy
---@field IsDarkMode fun(): boolean
---@field DarkModeThemes fun() sets the themes for dark mode on or off

---@type DungeonJournalNamespace?
ForeverDungeonJournal_NS = nil

---The journal's main window.
---@class DungeonJournalFrame : Frame
---@field routePanel Frame
---@field questParchment Texture
---@field questInsetEdges Texture[]

---The journal's options window.
---@class DungeonJournalSettings : Frame
---@field fdjNine? Frame the copy of the game's own window border

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---@class WindToolsAddon
---@field Modules {Skins: {CreateShadow: fun(self: table, frame: Frame)}}

---WindTools' global: { W, F, ... }.
---@class WindToolsGlobal
---@field [1] WindToolsAddon

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in the profile (Core.lua's P[NAME]).
---@class DungeonJournalSkinSettings
---@field darkQuests boolean the quest pages dark instead of parchment
---@field font boolean ElvUI's font in the journal
---@field opaque boolean the windows and menus without ElvUI's see-through alpha
---@field shadow boolean Eltruism's or WindTools' shadow round the windows and menus

---Shadow.lua.
---@class DungeonJournalSkinShadow
---@field variants {eltruism: string, windtools: string}
---@field AddonLoaded fun(): boolean
---@field Variant fun(): string?
---@field Update fun(frame: Frame)

---Watch.lua.
---@class DungeonJournalSkinWatch
---@field INTERVAL number
---@field Await fun(owner: table, key: string, found: fun(frame: Frame))
---@field Add fun(frame: Frame, visitor: fun(child: Frame, parent: Frame))
---@field Start fun()

---A frame Watch.lua waits for: the table it will be in, and its key there.
---@class DungeonJournalSkinAwaited
---@field owner table
---@field key string
---@field found fun(frame: Frame)

---A frame Watch.lua watches.
---@class DungeonJournalSkinWatched
---@field frame Frame
---@field visitor fun(child: Frame, parent: Frame)
---@field count number the children it had at the last visit

---A painted panel: what it is, and the colours the journal gave it last.
---@class DungeonJournalSkinPanel
---@field button boolean a button or text box, which can be lit
---@field window boolean a window or menu, not a panel in one
---@field r number the back
---@field g number
---@field b number
---@field a number
---@field br number the border
---@field bg number
---@field bb number
---@field ba number

---Skin.lua.
---@class DungeonJournalSkinSkin
---@field kinds table<string, string>
---@field Kind fun(frame: Frame): string?
---@field HideTextures fun(frame: Frame, layer: string?)
---@field Window fun(frame: Frame)
---@field Part fun(frame: Frame, parent: Frame)
---@field Tab fun(tab: Frame)
---@field Refresh fun()

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class DungeonJournalSkinNamespace
---@field NAME string
---@field FDJ DungeonJournalNamespace the journal's; nil without it, and then only Core.lua runs
---@field db fun(): DungeonJournalSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Shadow DungeonJournalSkinShadow
---@field Watch DungeonJournalSkinWatch
---@field Skin DungeonJournalSkinSkin
---@field Look {Start: fun(), Fonts: fun()}
---@field Journal {Start: fun()}
---@field Log fun(category: string, text: string, problem: string?)
