-- The plugin's page in ElvUI's options (/ec > ProfessionsForever Skin): every option read and
-- written by its own key in the profile, and ProfessionsForever repainted at once.

local NAME, ns = ... ---@type string, ElvUIPFSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)

---@param info string[]
---@return boolean|string
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean|string]]
end

---@param info string[]
---@param value boolean|string
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not ns.look:HasShadowAddon()
end

---The use button is greyed out without the skin in ProfessionsForever, or once it is the skin.
---@return boolean
local function inUse()
    return not ns.Skin.registered or ns.Skin.InUse()
end

---Adds the page; LibElvUIPlugin calls it once ElvUI_Options is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.use = ACH:Execute(L.USE, L.USE_DESC, 2, ns.Skin.Use, nil, nil, nil, nil, nil, inUse)
    page.args.font = ACH:Toggle(L.font_TITLE, L.font_DESC, 3, nil, nil, "full")
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 4, nil, nil, "full", nil, nil, noShadow)
    page.args.opaque = ACH:Toggle(L.opaque_TITLE, L.opaque_DESC, 4.5, nil, nil, "full")
    local styles = ns.Bars.styles
    local barStyles = { [styles.xp] = L.bars_XP, [styles.value] = L.bars_VALUE, [styles.art] = L.bars_ART }
    page.args.bars = ACH:Select(L.bars_TITLE, L.bars_DESC, 5, barStyles)
    page.args.gain = ACH:Toggle(L.gain_TITLE, L.gain_DESC, 6, nil, nil, "full")
    page.args.iconBorders = ACH:Toggle(L.iconBorders_TITLE, L.iconBorders_DESC, 7, nil, nil, "full")
    page.args.allIcons = ACH:Toggle(L.allIcons_TITLE, L.allIcons_DESC, 8, nil, nil, "full")
    E.Options.args[NAME] = page
end
