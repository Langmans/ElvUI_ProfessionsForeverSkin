-- ProfessionsForever's skill bars under the skin. With the bars setting on an ElvUI style they are
-- drawn as ElvUI's data bars are: flat in its status bar texture, in the experience or value
-- colour, on its transparent backdrop, without the game's animated art ProfessionsForever lays over
-- them. With the gain setting the header's bar shows the selected recipe's expected skill-ups past
-- the skill, in ElvUI's rested colour, as its experience bar shows rested experience.

local _, ns = ... ---@type string, ElvUIPFSkinNamespace
local E = ElvUI[1]

local Bars = {}
ns.Bars = Bars

-- The bars setting's values: ProfessionsForever's art, ElvUI's experience or value colour.
Bars.styles = { art = "art", xp = "xp", value = "value" }

-- The backdrop under each bar the skin dressed. Weak keys.
---@type table<StatusBar, Frame>
local backdrops = setmetatable({}, { __mode = "k" })

local UI ---@type ProfessionsForeverUI
local ownSetArtBar ---@type fun(art: table, key: (string|number)?, level: number, max: number)
local ownSetSkillStrip ---@type fun(f: table, recipeID: number, skill: number, crafts: number?, cap: number?): boolean
-- The segment on the header's bar, made once there is one.
local gain ---@type Texture?
-- The skill the selected recipe's crafts are expected to reach.
local gainTo ---@type number?
local recolouring = false

---Whether the bars are drawn flat now.
---@return boolean
local function flat()
    return ns.Skin.InUse() and ns.db().bars ~= Bars.styles.art
end

---Fills a bar in the colour of the bars setting.
---@param bar StatusBar
local function fill(bar)
    local c = E.media.rgbvaluecolor ---@type ElvUIColor
    local a = 1 ---@type number
    if ns.db().bars == Bars.styles.xp then
        c = E.db.databars.colors.experience --[[@as ElvUIColor]]
        a = c.a or 1
    end
    recolouring = true
    bar:SetStatusBarColor(c.r, c.g, c.b, a)
    recolouring = false
end

---After ProfessionsForever colours a bar: ElvUI's colour over it while the bars are flat.
---@param bar StatusBar
local function recolour(bar)
    if not recolouring and flat() then fill(bar) end
end

---The painter's part for a bar, at UI:SkinBar and every ApplySkin: `on` while it is the skin.
---@param bar StatusBar
---@param on boolean
function Bars.Paint(bar, on)
    local backdrop = backdrops[bar]
    if on and not backdrop then
        backdrop = CreateFrame("Frame", nil, bar)
        backdrop:SetOutside(bar)
        backdrop:SetFrameLevel(math.max(0, bar:GetFrameLevel() - 1))
        backdrop:SetTemplate("Transparent")
        backdrops[bar] = backdrop
        hooksecurefunc(bar, "SetStatusBarColor", recolour)
    end
    if backdrop then backdrop:SetShown(on and flat()) end
    if on and flat() then fill(bar) end
end

---ProfessionsForever's SetArtBar, now: no art while the bars are flat.
---@param art table
---@param key (string|number)? the skill line, "overview", or nil for no art
---@param level number
---@param max number
local function setArtBar(art, key, level, max)
    if flat() then key = nil end
    ownSetArtBar(art, key, level, max)
end

---The header's skill bar, once ProfessionsForever built its window.
---@return StatusBar?
local function header()
    local f = UI.frame
    local rank = f and f.rank
    local box = rank and rank.flat
    return box and box.bar
end

---Shows the expected skill-ups on the header's bar, from the skill to where the crafts take it,
---cut at the bar's end; hidden on the Overview, without crafts, or with the setting off.
function Bars.UpdateGain()
    local bar = header()
    if not bar then return end
    if not gain then gain = bar:CreateTexture(nil, "ARTWORK") end
    local value = bar:GetValue()
    local show = ns.Skin.InUse() and ns.db().gain == true and UI.page ~= "overview" and gainTo ~= nil
    if not show or gainTo <= value then
        gain:Hide()
        return
    end
    local low, high = bar:GetMinMaxValues()
    local scale = bar:GetWidth() / math.max(high - low, 1)
    local c = E.db.databars.colors.rested --[[@as ElvUIColor]]
    gain:SetTexture(E.media.normTex)
    gain:SetVertexColor(c.r, c.g, c.b, c.a)
    gain:ClearAllPoints()
    gain:SetPoint("LEFT", bar, "LEFT", (value - low) * scale, 0)
    gain:SetWidth((math.min(gainTo, high) - value) * scale)
    gain:SetHeight(bar:GetHeight())
    gain:Show()
end

---ProfessionsForever's SetSkillStrip, now: where the selected recipe takes the skill is kept for
---the header's bar.
---@param f table the strip
---@param recipeID number
---@param skill number
---@param crafts number?
---@param cap number?
---@return boolean
local function setSkillStrip(f, recipeID, skill, crafts, cap)
    local shown = ownSetSkillStrip(f, recipeID, skill, crafts, cap)
    local data = f.data ---@type {to: number?}?
    gainTo = shown and data and data.to or nil
    Bars.UpdateGain()
    return shown
end

---After every ApplySkin and a setting: the bars drawn again by ProfessionsForever, which takes
---the art on or off and colours them, then the expected skill-ups.
function Bars.Restyle()
    if UI.RefreshSkillBars then UI:RefreshSkillBars() end
    Bars.UpdateGain()
end

---The backdrop the skin keeps under a bar, if it made one.
---@param bar StatusBar
---@return Frame?
function Bars.BackdropOf(bar)
    return backdrops[bar]
end

---The expected skill-ups segment, once made.
---@return Texture?
function Bars.Gain()
    return gain
end

---Takes over ProfessionsForever's SetArtBar and SetSkillStrip and follows its header.
---@param pfUI ProfessionsForeverUI
function Bars.Hook(pfUI)
    UI = pfUI
    if UI.SetArtBar then
        ownSetArtBar, UI.SetArtBar = UI.SetArtBar, setArtBar
    end
    if UI.SetSkillStrip then
        ownSetSkillStrip, UI.SetSkillStrip = UI.SetSkillStrip, setSkillStrip
    end
    if UI.RefreshHeader then hooksecurefunc(UI, "RefreshHeader", Bars.UpdateGain) end
end
