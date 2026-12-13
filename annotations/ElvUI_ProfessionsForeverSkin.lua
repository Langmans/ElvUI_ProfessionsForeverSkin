---@meta
-- Editor-only types: the parts of ElvUI, ProfessionsForever, Eltruism and WindTools the plugin
-- touches, as their own code defines them (ElvUI's General\Core.lua, Toolkit.lua and Skins.lua;
-- ProfessionsForever's Libs\ThreeLightsLib\Skin.lua), and the plugin's own tables. Not in the .toc,
-- not in releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] {general: {font: string, fontStyle: string}, [string]: table} profile defaults (P)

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
---@field normTex string the status bar texture of General > Media

---@class ElvUIEngine
---@field media ElvUIMedia
---@field TexCoords number[] left, right, top, bottom: how its Crop Icons setting cuts icons
---@field db table<string, any>|{general: {font: string, fontStyle: string}} the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper, LSM: LibSharedMedia}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ElvUIPFSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)
---@field CanFlagSlug fun(self: ElvUIEngine, outline: string?): boolean? whether the style may take SLUG (General > Font Slug)
---@field SetFontShadow fun(self: ElvUIEngine, font: FontString, style: string, shadow: boolean) ElvUI's shadow for a style

---@class ElvUIPFSkinModule
---@field GetName fun(self: ElvUIPFSkinModule): string
---@field SecureHook fun(self: ElvUIPFSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): what the plugin uses of it.
---@class ElvUISkins
---@field AddCallbackForAddon fun(self: ElvUISkins, addonName: string, name: string, func: fun())
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleCheckBox fun(self: ElvUISkins, checkBox: Frame)
---@field [string] fun(self: ElvUISkins, frame: Frame)

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table
---@field Select fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, values: table<string, string>, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Execute fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, func: function, image: string?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table

---@class LibSharedMedia
---@field Fetch fun(self: LibSharedMedia, mediaType: string, name: string): string

---ElvUI's Toolkit adds these to every frame.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?, glossTex: string|boolean?, ignoreUpdates: boolean?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field shadow? Frame the shadow CreateShadow made
---@field customBackdropAlpha? number the alpha SetTemplate gives the backdrop over the template's
---@field SetBackdropColor fun(self: Frame, r: number, g: number, b: number, a: number?) BackdropTemplateMixin's, which SetTemplate mixes in
---@field SetBackdropBorderColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field SetOutside fun(self: Frame, anchor: table?, x: number?, y: number?)
---@field icon? Texture ProfessionsForever's name for the icon of a row, tab or card

---ElvUI's Toolkit adds CreateBackdrop to textures too: a templated frame round it on its parent.
---@class Texture
---@field CreateBackdrop fun(self: Texture, template: string?)
---@field backdrop? Frame the frame CreateBackdrop made

---ProfessionsForever's main window, as far as the skin reaches: the header's skill bar in its box.
---@class ProfessionsForeverWindow: Frame
---@field rank? ProfessionsForeverRank

---@class ProfessionsForeverRank
---@field flat? ProfessionsForeverRankBox

---@class ProfessionsForeverRankBox
---@field bar? StatusBar

---A skin in ProfessionsForever's skin system (UI.skins): its colours as { r, g, b, a } lists.
---@class ProfessionsForeverSkinSpec
---@field name string shown in its Theme list
---@field painter string the key of the painter that draws its frames
---@field accent number[]
---@field backing number[] the solid layer under an opaque window
---@field window {bg: number[], border: number[]}
---@field panel {bg: number[], border: number[]}
---@field button {bg: number[], border: number[]}
---@field available fun(): boolean
---@field liveAccent? fun(): number[]
---@field liveFont? fun(): string, string
---@field needsReload? boolean it drew something only a reload takes off

---A painter (UI.AddPainter): paint and clear a skinned frame, a button's selection and hover, the
---game's boxes, a status bar.
---@class ProfessionsForeverPainter
---@field paint fun(f: table): boolean
---@field clear fun(f: table)
---@field select fun(b: table): boolean
---@field hover fun(b: table, over: boolean): boolean
---@field input fun(w: table): boolean
---@field bar fun(bar: table, on: boolean): string?

---ProfessionsForever's skin system (ThreeLightsLib's Skin.lua): what the plugin uses of it.
---@class ProfessionsForeverUI
---@field skins table<string, ProfessionsForeverSkinSpec>
---@field skinOrder string[]
---@field AddPainter fun(key: string, painter: ProfessionsForeverPainter)
---@field ApplySkin fun(self: ProfessionsForeverUI) everything restyled with the active skin
---@field Opt fun(key: string): any an appearance option, or its default
---@field SetOpt fun(key: string, value: any)
---@field TrimIcon fun(texture: Texture)
---@field Text fun(self: ProfessionsForeverUI, parent: Frame, size: (string|number)?, justify: string?): FontString a text in the chosen font, with a drop shadow
---@field frame? ProfessionsForeverWindow the main window, once built
---@field page? string the page shown: "overview", "recipes", ...
---@field rows? table[] the recipe list's rows
---@field UpdateList? fun(self: ProfessionsForeverUI)
---@field RefreshOverview? fun(self: ProfessionsForeverUI) fills the Overview, making its cards the first time
---@field RefreshProfessions? fun(self: ProfessionsForeverUI) fills the profession tabs, making new ones
---@field RefreshHeader? fun(self: ProfessionsForeverUI)
---@field RefreshSkillBars? fun(self: ProfessionsForeverUI) draws every skill bar again
---@field SetArtBar? fun(art: table, key: any, level: number, max: number) the game's animated art on a skill bar, or none for a nil key
---@field SetSkillStrip? fun(f: table, recipeID: number, skill: number, crafts: number?, cap: number?): boolean the recipe's skill-up strip; f.data.to the skill its crafts reach

---ProfessionsForever's global; nil without it.
---@class ProfessionsForeverGlobal
---@field UI ProfessionsForeverUI?

---@type ProfessionsForeverGlobal?
ProfessionsForever = nil

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings in ElvUI's profile (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings in ElvUI's private settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---WindTools' global: its namespace, [1] the addon with its modules.
---@class WindToolsGlobal
---@field [1] {Modules: {Skins: {CreateShadow: fun(self: table, frame: table)}}}

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in ElvUI's profile (E.db[NAME]).
---@class ElvUIPFSkinSettings
---@field shadow boolean Eltruism's or WindTools' shadow round ProfessionsForever's windows
---@field font boolean ElvUI's general font for ProfessionsForever's text
---@field opaque boolean windows on ElvUI's solid backdrop instead of the transparent one
---@field bars string the skill bars' style, one of Bars.styles
---@field gain boolean the expected skill-ups on the header's skill bar
---@field iconBorders boolean ElvUI's border round the icons
---@field allIcons boolean also the icons ProfessionsForever does not crop

---Icons.lua.
---@class ElvUIPFSkinIcons
---@field Watch fun(window: Frame)
---@field Search fun(window: Frame)
---@field Restyle fun()
---@field Hook fun(pfUI: ProfessionsForeverUI)

---Bars.lua.
---@class ElvUIPFSkinBars
---@field styles {art: string, xp: string, value: string}
---@field Paint fun(bar: StatusBar, on: boolean)
---@field UpdateGain fun()
---@field Restyle fun()
---@field BackdropOf fun(bar: StatusBar): Frame?
---@field Gain fun(): Texture?
---@field Hook fun(pfUI: ProfessionsForeverUI)

---Shadow.lua.
---@class ElvUIPFSkinShadow
---@field variants {eltruism: string, windtools: string}
---@field AddonLoaded fun(): boolean
---@field Variant fun(): string?
---@field Update fun(frame: table)

---Skin.lua.
---@class ElvUIPFSkinSkin
---@field REQUIRED string[] what of ProfessionsForever's UI the skin uses
---@field registered boolean? the skin is in ProfessionsForever
---@field Register fun()
---@field InUse fun(): boolean
---@field Use fun()
---@field Refresh fun()
---@field BackdropOf fun(f: table): Frame?

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class ElvUIPFSkinNamespace
---@field NAME string
---@field db fun(): ElvUIPFSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Shadow ElvUIPFSkinShadow
---@field Icons ElvUIPFSkinIcons
---@field Bars ElvUIPFSkinBars
---@field Skin ElvUIPFSkinSkin
---@field Log fun(category: string, text: string, problem: string?)
