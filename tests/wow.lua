-- A simulated client for the plugin. ElvUI: E with its media, profile, private settings and options,
-- SetTemplate and CreateShadow as Toolkit.lua has them, the Skins module's addon callbacks and
-- handlers, LibElvUIPlugin, AceLocale, SharedMedia and LibAceConfigHelper. ProfessionsForever: its
-- global and the skin system of its ThreeLightsLib (Libs/ThreeLightsLib/Skin.lua) as far as the
-- plugin reaches into it: skins, skinOrder, painters, Opt/SetOpt, ApplySkin running every painter
-- the way ApplyBackdrop does, SetSelected, SetHover, inputs, bars and fonts. Eltruism and WindTools:
-- their shadow settings and shadow makers. NewClient() resets the globals, loads the .toc's files,
-- then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_ProfessionsForeverSkin
---@field pf boolean? default true: ProfessionsForever is loaded
---@field pfMissing string? ProfessionsForever's UI lacks this field (an update changed its skin system)
---@field pfSkin string? the skin saved in ProfessionsForever's settings, default its own ("forever")
---@field noOptions boolean? ElvUI_Options not loaded
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on
---@field fontStyle string? ElvUI's General > Font Outline, default OUTLINE
---@field fontSlug boolean? ElvUI's General > Font Slug, default on

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_ProfessionsForeverSkin"
    local client = { modules = {}, ns = {}, NAME = name, errors = {}, applied = 0 }

    -- The error handler (BugSack's, the error frame): records what it is handed.
    function geterrorhandler()
        return function(message)
            client.errors[#client.errors + 1] = message
        end
    end

    function hooksecurefunc(object, method, hook)
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    STANDARD_TEXT_FONT = "Fonts\\FRIZQT__.TTF"

    ---A texture: a file or a colour, shown or hidden.
    ---@return table
    local function Texture()
        local t = { shown = true }
        function t:SetColorTexture(r, g, b, a)
            self.color = { r, g, b, a }
        end
        function t:Show()
            self.shown = true
        end
        function t:Hide()
            self.shown = false
        end
        return t
    end

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing) and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@return table
    local function Frame(kind, parent)
        local f = { kind = kind or "Frame", children = {}, scripts = {}, shown = true, parent = parent }
        -- A child sits one level above its parent, as the client stacks them.
        f.level = parent and parent.level + 1 or 1
        if parent then parent.children[#parent.children + 1] = f end
        function f:GetObjectType()
            return self.kind
        end
        function f:IsObjectType(objectType)
            return self.kind == objectType
        end
        function f:GetParent()
            return self.parent
        end
        function f:CreateTexture()
            return Texture()
        end
        function f:SetAllPoints(target)
            self.allPoints = target
        end
        function f:GetFrameLevel()
            return self.level
        end
        function f:SetFrameLevel(level)
            self.level = level
        end
        function f:EnableMouse(enable)
            self.mouse = enable
        end
        function f:IsEnabled()
            return self.enabled ~= false
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:IsShown()
            return self.shown
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        function f:HookScript(script, fn)
            local old = self.scripts[script]
            self.scripts[script] = function(...)
                if old then old(...) end
                fn(...)
            end
        end
        function f:SetBackdrop(backdrop)
            self.backdrop = backdrop
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
        end
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        ---Toolkit.lua's CreateShadow: a shadow frame of the given size round the frame.
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow.length = size
        end
        -- What a status bar and a font string are asked here.
        function f:SetStatusBarTexture(texture)
            self.barTexture = texture
        end
        function f:SetFont(path, size, flags)
            self.font = { path, size, flags }
            return true
        end
        function f:SetShadowColor(r, g, b, a)
            self.textShadow = self.textShadow or {}
            self.textShadow.color = { r, g, b, a }
        end
        function f:SetShadowOffset(x, y)
            self.textShadow = self.textShadow or {}
            self.textShadow.offset = { x, y }
        end
        return f
    end
    client.Frame = Frame
    function CreateFrame(kind, _, parent)
        return Frame(kind, parent)
    end
    UIParent = Frame("Frame")

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return {
            type = "group",
            name = groupName,
            desc = desc,
            order = order,
            childGroups = childGroups,
            get = get,
            set = set,
            args = {},
        }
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
    function ACH:Execute(execName, desc, order, func, _, _, width, _, _, disabled)
        return {
            type = "execute",
            name = execName,
            desc = desc,
            order = order,
            func = func,
            width = width,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    -- SharedMedia: every font name is a file in its folder here.
    local LSM = {
        Fetch = function(_, mediaType, mediaName)
            return "Interface\\SharedMedia\\" .. mediaType .. "\\" .. mediaName
        end,
    }
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = setmetatable({}, {
                    __newindex = function(t, k, v)
                        rawset(t, k, v == true and k or v)
                    end,
                })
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
    function LibStub(libName)
        return assert(libs[libName], "no library " .. libName)
    end

    -- ElvUI: the engine, its profile defaults (P), private defaults (V) and media.
    local E = { frames = {}, Libs = { ACH = ACH, LSM = LSM } }
    local P, V = { general = { font = "PT Sans Narrow", fontStyle = "OUTLINE" } }, { general = {} }
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.09, g = 0.52, b = 0.82 },
        blankTex = "Interface\\ElvUI\\Blank",
        normTex = "Interface\\ElvUI\\NormTex",
    }
    -- How ElvUI crops icons, from its Crop Icons setting (Toolkit.lua); the default crops most.
    E.TexCoords = { 0.08, 0.92, 0.08, 0.92 }
    E.Options = not opts.noOptions and { args = {} } or nil
    client.E = E

    ---Toolkit.lua's SetTemplate: ElvUI's blank backdrop, its colours (the faded one for
    ---"Transparent", the frame's customBackdropAlpha over the alpha) and the border colour.
    function E:SetTemplate(frame, template)
        frame.template = template or "Default"
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        local a = frame.customBackdropAlpha or (template == "Transparent" and c.a) or 1
        frame:SetBackdropColor(c.r, c.g, c.b, a)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
        self.frames[frame] = true
    end
    ---Where ElvUI reads its media again (after a colour or font option, a new profile).
    function E:UpdateMedia(_) end
    ---Initialize.lua's: whether a font style may take the SLUG flag (General > Font Slug).
    function E:CanFlagSlug(outline)
        if not self.global.general.fontSlug then return end
        return not outline
            or (not outline:find("SHADOW") and not outline:find("MONOCHROME") and not outline:find("THICKOUTLINE"))
    end
    ---Initialize.lua's: a drop shadow only for a SHADOW style, fainter with an outline.
    function E:SetFontShadow(font, style, shadow)
        font:SetShadowColor(0, 0, 0, shadow and (style == "" and 1 or 0.6) or 0)
        font:SetShadowOffset(shadow and 1 or 0, shadow and -1 or 0)
    end

    local S = { callbacks = {} }
    ---S:AddCallbackForAddon runs the function once ElvUI's skins are up and the addon is loaded.
    function S:AddCallbackForAddon(addonName, _, fn)
        self.callbacks[#self.callbacks + 1] = { addon = addonName, fn = fn }
    end
    -- Skins.lua's handlers: each marks the frame with what handled it, and counts.
    for _, handler in ipairs({ "HandleEditBox", "HandleCheckBox" }) do
        S[handler] = function(_, frame)
            frame.handled = handler
            frame.handledTimes = (frame.handledTimes or 0) + 1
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
    local G = { general = { fontSlug = true } }
    ElvUI = { E, {}, V, P, G }

    -- ProfessionsForever's global and the skin system of its ThreeLightsLib.
    _G.ProfessionsForever = nil
    if opts.pf ~= false then
        local UI = client.pfUI or {}
        local saved = { skin = opts.pfSkin }
        local defaults = { skin = "forever", font = "Fonts\\FRIZQT__.TTF", fontSize = 12, opacity = 0.96 }
        local flat = { bg = { 0.1, 0.1, 0.1, 1 }, border = { 0.3, 0.3, 0.3, 1 } }
        UI.skinOrder = { "dark", "forever" }
        UI.skins = {
            dark = { name = "Modern Dark", accent = { 0.2, 0.6, 1 }, window = flat, panel = flat, button = flat },
            forever = { name = "Forever", accent = { 1, 0.82, 0 }, window = flat, panel = flat, button = flat },
        }
        UI.GAME_FONT = defaults.font
        ---Crops the border drawn into the game's icons.
        function UI.TrimIcon(texture)
            texture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        end
        function UI.Opt(key)
            local v = saved[key]
            if v == nil then return defaults[key] end
            return v
        end
        function UI.SetOpt(key, value)
            saved[key] = value
        end
        ---The skin in use: the chosen one, or the default while that one is not there.
        local function Skin()
            return UI.skins[UI.Opt("skin")] or UI.skins[defaults.skin]
        end
        UI.ActiveSkin = Skin
        local painters, painterList = {}, {}
        UI.painters = painters
        function UI.AddPainter(key, painter)
            painters[key] = painter
            painterList[#painterList + 1] = painter
        end
        local skinned, inputs, bars, texts = {}, {}, {}, {}
        ---ApplyBackdrop: the opaque backing, every other painter's clear, the active painter's
        ---paint, else the skin's flat colours.
        local function ApplyBackdrop(f)
            local skin = Skin()
            if f.libOpaque then
                f.libBacking = f.libBacking or Texture()
                f.libBacking:Show()
            end
            local active = painters[skin.painter]
            for _, p in ipairs(painterList) do
                if p ~= active then p.clear(f) end
            end
            if active and active.paint(f) then return end
            f:SetBackdrop({ flat = true })
            local c = skin[f.libKind] or skin.panel
            f:SetBackdropColor(unpack(c.bg))
            f:SetBackdropBorderColor(unpack(c.border))
        end
        function UI:Skin(f, kind, opaque)
            f.libKind = kind or "panel"
            f.libOpaque = opaque or nil
            skinned[#skinned + 1] = f
            ApplyBackdrop(f)
            return f
        end
        function UI:Reskin(f)
            ApplyBackdrop(f)
        end
        function UI.SetSelected(b, on)
            b.selected = on and true or nil
            local p = painters[Skin().painter]
            if p and p.select and p.select(b) then return end
            b.flatSelected = b.selected
        end
        function UI.SetHover(b, over)
            local p = painters[Skin().painter]
            if p and p.hover and p.hover(b, over) then return end
            b.flatHover = over
        end
        local function ApplyInput(w)
            local p = painters[Skin().painter]
            if p and p.input and p.input(w) then w.libPainted = true end
        end
        function UI:SkinInput(w, kind)
            w.libInput = kind
            inputs[#inputs + 1] = w
            ApplyInput(w)
            return w
        end
        function UI:CheckBox(parent)
            local cb = Frame("CheckButton", parent)
            cb.libInput = "check"
            inputs[#inputs + 1] = cb
            ApplyInput(cb)
            return cb
        end
        local function ApplyBar(bar)
            local active, texture = painters[Skin().painter], nil
            for _, p in ipairs(painterList) do
                if p.bar then texture = p.bar(bar, p == active) or texture end
            end
            bar:SetStatusBarTexture(texture or "WHITE8x8")
        end
        function UI:SkinBar(bar)
            bars[#bars + 1] = bar
            ApplyBar(bar)
            return bar
        end
        ---SetFontSafe: the chosen font, or the skin's live font while it has one.
        local function SetFont(fs)
            local path, flag = UI.Opt("font"), ""
            local s = Skin()
            if s.liveFont then
                path, flag = s.liveFont()
            end
            fs:SetFont(path, UI.Opt("fontSize"), flag or "")
        end
        ---A font string in the chosen font, with ProfessionsForever's own drop shadow.
        function UI:Text(parent)
            local fs = Frame("FontString", parent)
            texts[#texts + 1] = fs
            SetFont(fs)
            fs:SetShadowColor(0, 0, 0, 1)
            fs:SetShadowOffset(1, -1)
            return fs
        end
        function UI:GetAccent()
            local s = Skin()
            if s.liveAccent then return s.liveAccent() end
            return UI.Opt("accent") or s.accent
        end
        function UI:ApplySkin()
            client.applied = client.applied + 1
            for _, f in ipairs(skinned) do
                ApplyBackdrop(f)
            end
            for _, w in ipairs(inputs) do
                ApplyInput(w)
            end
            for _, bar in ipairs(bars) do
                ApplyBar(bar)
            end
            for _, fs in ipairs(texts) do
                SetFont(fs)
            end
        end
        if opts.pfMissing then UI[opts.pfMissing] = nil end
        _G.ProfessionsForever = { UI = UI }
        client.pfUI, client.pfSaved = UI, saved
    end

    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end

    -- Login: ElvUI reads the profile and private settings, defaults included; its Skins module
    -- runs the addon callbacks of loaded addons, then the plugins' modules start.
    E.db = copy(P)
    E.private = copy(V)
    E.global = copy(G)
    if opts.fontStyle then E.db.general.fontStyle = opts.fontStyle end
    if opts.fontSlug ~= nil then E.global.general.fontSlug = opts.fontSlug end
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its private skin settings, and its Skins module's CreateShadow.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.private.WT = { skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false } }
        local skins = {
            CreateShadow = function(_, frame)
                frame.shadow = Frame("Frame", frame)
                frame.shadow.wind = true
            end,
        }
        _G.WindTools = { { Modules = { Skins = skins } } }
    end
    -- Eltruism: its profile's shadow settings and ShadowColor, which colours a shadow its way.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = { skins = { shadow = { enable = opts.eltruism, length = 4 } } }
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
        }
    end
    for _, cb in ipairs(S.callbacks) do
        if cb.addon == "ProfessionsForever" and opts.pf ~= false then cb.fn() end
    end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---The skin the plugin added to ProfessionsForever, under its key.
    ---@return table?
    function client:Skin()
        return self.pfUI and self.pfUI.skins[self.NAME]
    end
    ---A frame ProfessionsForever registers with its skin system, as UI:Skin(frame, kind, opaque).
    ---@param kind string window, panel, button or input
    ---@param opaque boolean?
    ---@param objectType string? default "Frame"; "Button" for a real button
    ---@return table
    function client:NewFrame(kind, opaque, objectType)
        return self.pfUI:Skin(Frame(objectType or "Frame", UIParent), kind, opaque)
    end
    ---Picks a skin in ProfessionsForever's options: saved, then everything restyled.
    ---@param key string
    function client:PickSkin(key)
        self.pfUI.SetOpt("skin", key)
        self.pfUI:ApplySkin()
    end
    ---The backdrop frame the skin keeps under a painted frame (the frame's last child it made).
    ---@param frame table
    ---@return table?
    function client:BackdropOf(frame)
        return self.ns.Skin.BackdropOf(frame)
    end
    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---An option on the plugin's page by its key.
    ---@param key string
    ---@return table
    function client:Option(key)
        return self:LoadOptions().args[key]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        self:LoadOptions().set({ key }, value)
    end
    ---The plugin's settings in the profile.
    function client:Db()
        return E.db[name]
    end
    return client
end
