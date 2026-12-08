-- The ElvUI skin, added to ProfessionsForever's own skin system (the global ProfessionsForever.UI
-- of its ThreeLightsLib), the way its EllesmereUI skin is: a skin in its Theme list and a painter
-- for it. The painter puts ElvUI's template on a backdrop frame under each frame, hidden again when
-- another skin takes over; ElvUI's skins dress the text and check boxes. Its colours, font, value
-- colour, bar texture and icon cropping come from ElvUI and follow it.

local NAME, ns = ... ---@type string, ElvUIPFSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)
local S = E:GetModule("Skins") ---@type ElvUISkins

local Skin = {}
ns.Skin = Skin

-- What of ProfessionsForever's UI the skin uses; without any of it, it stays out.
Skin.REQUIRED = { "AddPainter", "skins", "skinOrder", "ApplySkin", "Opt", "SetOpt", "TrimIcon", "Text" }

-- ElvUI's template for each kind of frame: windows and the panels in them on the transparent
-- backdrop, buttons and text boxes on the default one.
local templates = { window = "Transparent", panel = "Transparent", button = "Default", input = "Default" }
-- ElvUI's handler for each kind of box ProfessionsForever makes from the game's templates.
local boxHandlers = { editbox = "HandleEditBox", numbox = "HandleEditBox", check = "HandleCheckBox" }

-- The backdrop under each painted frame, the frames under the pointer, the boxes ElvUI dressed and
-- the icons cropped. Weak keys.
---@type table<table, Frame>
local backdrops = setmetatable({}, { __mode = "k" })
---@type table<table, boolean>
local hovered = setmetatable({}, { __mode = "k" })
---@type table<table, boolean>
local handled = setmetatable({}, { __mode = "k" })
---@type table<Texture, boolean>
local icons = setmetatable({}, { __mode = "k" })
-- The texts made through UI:Text, for their shadow. Weak keys.
---@type table<FontString, boolean>
local texts = setmetatable({}, { __mode = "k" })

local UI ---@type ProfessionsForeverUI ProfessionsForever's UI, once the skin is in it
local ownTrim ---@type fun(texture: Texture) ProfessionsForever's own icon cropping
-- ProfessionsForever's own UI:Text.
local ownText ---@type fun(self: ProfessionsForeverUI, parent: Frame, size: (string|number)?, justify: string?): FontString

---ElvUI's General > Font Outline as FontTemplate (Toolkit.lua) turns it into what the game takes:
---NONE is no flag, SLUG is added where General > Font Slug allows it, and a SHADOW style is a
---drop shadow rather than a flag.
---@return string flags
---@return boolean shadow
local function fontStyle()
    local style = E.db.general.fontStyle
    if style == "NONE" then style = "" end
    if E:CanFlagSlug(style) then style = style .. "SLUG" end
    if style:sub(1, 6) == "SHADOW" then return style:sub(7), true end
    return style, false
end

---ElvUI's general font and outline, for every text of ProfessionsForever.
---@return string path, string flags
local function liveFont()
    return E.Libs.LSM:Fetch("font", E.db.general.font), (fontStyle())
end

-- The skin as ProfessionsForever reads one: colours as { r, g, b, a } lists, filled from ElvUI's
-- media by fill().
---@type ProfessionsForeverSkinSpec
local skin = {
    name = L.SKIN_NAME,
    painter = NAME,
    accent = {},
    backing = {},
    window = { bg = {}, border = {} },
    panel = { bg = {}, border = {} },
    button = { bg = {}, border = {} },
    available = function()
        return true
    end,
}
-- The parts whose border is ElvUI's border colour.
local parts = { skin.window, skin.panel, skin.button }
function skin.liveAccent()
    return skin.accent
end

---@param list number[]
---@param c ElvUIColor
---@param a number?
local function put(list, c, a)
    list[1], list[2], list[3], list[4] = c.r, c.g, c.b, a
end

---Takes ElvUI's colours and the font switch into the skin.
local function fill()
    local m = E.media
    put(skin.window.bg, m.backdropfadecolor, m.backdropfadecolor.a)
    put(skin.panel.bg, m.backdropcolor, 1)
    put(skin.button.bg, m.backdropcolor, 1)
    for _, part in ipairs(parts) do
        put(part.border, m.bordercolor, 1)
    end
    put(skin.accent, m.rgbvaluecolor)
    put(skin.backing, m.backdropcolor)
    skin.liveFont = ns.db().font and liveFont or nil
end

---Colours a painted frame for its state: the border in the value colour while it is selected,
---focused or under the pointer, a selected button filled faintly with it too.
---@param f table
local function colour(f)
    local m = E.media
    local backdrop, v, bg = backdrops[f], m.rgbvaluecolor, m.backdropcolor
    -- A plain frame registered as a button (a tile) has no enabled state.
    local enabled = not f.IsEnabled or f:IsEnabled() == true ---@type boolean
    local lit = f.selected == true or f.libFocus == true or (hovered[f] == true and enabled) ---@type boolean
    local c = lit and v or m.bordercolor
    backdrop:SetBackdropBorderColor(c.r, c.g, c.b, 1)
    if f.libKind ~= "button" then return end
    if f.selected then
        backdrop:SetBackdropColor(bg.r * 0.75 + v.r * 0.25, bg.g * 0.75 + v.g * 0.25, bg.b * 0.75 + v.b * 0.25, 1)
    else
        backdrop:SetBackdropColor(bg.r, bg.g, bg.b, 1)
    end
end

---The backdrop frame under a painted frame, made the first time.
---@param f table
---@return Frame
local function backdropOf(f)
    local backdrop = backdrops[f]
    if not backdrop then
        backdrop = CreateFrame("Frame", nil, f)
        backdrop:SetAllPoints(f)
        backdrop:EnableMouse(false)
        backdrops[f] = backdrop
    end
    return backdrop
end

---@type ProfessionsForeverPainter
local painter = {
    ---ProfessionsForever's own backdrop and backing off, ElvUI's template one level under the
    ---frame; windows at ElvUI's alpha times ProfessionsForever's opacity, with the shadow.
    paint = function(f)
        local backdrop = backdropOf(f)
        local window = f.libKind == "window"
        f:SetBackdrop(nil)
        if f.libBacking then f.libBacking:Hide() end
        backdrop:SetFrameLevel(math.max(0, f:GetFrameLevel() - 1))
        backdrop.customBackdropAlpha = window and E.media.backdropfadecolor.a * UI.Opt("opacity") or nil
        backdrop:SetTemplate(templates[f.libKind] or templates.panel)
        colour(f)
        backdrop:Show()
        if window then ns.Shadow.Update(backdrop) end
        return true
    end,
    clear = function(f)
        local backdrop = backdrops[f]
        if backdrop then backdrop:Hide() end
    end,
    select = function(b)
        if not backdrops[b] then return false end
        colour(b)
        return true
    end,
    hover = function(b, over)
        if not backdrops[b] then return false end
        hovered[b] = over
        colour(b)
        return true
    end,
    ---ElvUI's skins on the game's text and check boxes. They stay until a reload.
    input = function(w)
        if not handled[w] then
            handled[w] = true
            S[boxHandlers[w.libInput] or boxHandlers.editbox](S, w)
        end
        skin.needsReload = true
        return true
    end,
    bar = function(_, on)
        return on and E.media.normTex or nil
    end,
}

---Crops an icon as ElvUI's Crop Icons setting says while the skin is in use, else as
---ProfessionsForever does.
---@param texture Texture
local function crop(texture)
    if Skin.InUse() then
        texture:SetTexCoord(unpack(E.TexCoords))
    else
        ownTrim(texture)
    end
end

---ProfessionsForever's TrimIcon, now: the icon kept to crop again on a skin change.
---@param texture Texture
local function trimIcon(texture)
    icons[texture] = true
    crop(texture)
end

---A text's shadow: ElvUI's (none with an outline) while the skin gives the font, else the drop
---shadow ProfessionsForever's UI:Text gives every text.
---@param fs FontString
local function shade(fs)
    if Skin.InUse() and ns.db().font then
        local style, shadow = fontStyle()
        E:SetFontShadow(fs, style, shadow)
    else
        fs:SetShadowColor(0, 0, 0, 1)
        fs:SetShadowOffset(1, -1)
    end
end

---ProfessionsForever's UI:Text, now: the text kept to shade again on a skin change.
---@param self ProfessionsForeverUI
---@param parent Frame
---@param size (string|number)?
---@param justify string?
---@return FontString
local function text(self, parent, size, justify)
    local fs = ownText(self, parent, size, justify)
    texts[fs] = true
    shade(fs)
    return fs
end

---After every ApplySkin: icons cropped and texts shaded for the skin now in use.
local function restyle()
    for texture in pairs(icons) do
        crop(texture)
    end
    for fs in pairs(texts) do
        shade(fs)
    end
end

---Adds the skin to ProfessionsForever, when its skin system has all the skin uses; else reports
---what it lacks as an error, so it shows in the error frame or BugSack.
function Skin.Register()
    local pf = _G.ProfessionsForever
    local pfUI = pf and pf.UI
    local missing = {}
    for _, key in ipairs(Skin.REQUIRED) do
        if not (pfUI and pfUI[key]) then missing[#missing + 1] = key end
    end
    if #missing > 0 then
        geterrorhandler()(NAME .. ": " .. L.REFUSED:format(table.concat(missing, ", ")))
        return
    end
    UI = pfUI --[[@as ProfessionsForeverUI]]
    fill()
    UI.skins[NAME] = skin
    UI.skinOrder[#UI.skinOrder + 1] = NAME
    UI.AddPainter(NAME, painter)
    ownTrim, UI.TrimIcon = UI.TrimIcon, trimIcon
    ownText, UI.Text = UI.Text, text
    hooksecurefunc(UI, "ApplySkin", restyle)
    Skin.registered = true
    if Skin.InUse() then UI:ApplySkin() end
end

---Whether the skin is the one picked in ProfessionsForever's settings.
---@return boolean
function Skin.InUse()
    return Skin.registered == true and UI.Opt("skin") == NAME
end

---Picks the skin in ProfessionsForever's settings, as its own Theme list does: restyled at once.
function Skin.Use()
    UI.SetOpt("skin", NAME)
    UI:ApplySkin()
end

---Takes ElvUI's media again, and repaints while the skin is in use.
function Skin.Refresh()
    if not Skin.registered then return end
    fill()
    if Skin.InUse() then UI:ApplySkin() end
end

---The backdrop the skin keeps under a frame, if it painted one.
---@param f table
---@return Frame?
function Skin.BackdropOf(f)
    return backdrops[f]
end
