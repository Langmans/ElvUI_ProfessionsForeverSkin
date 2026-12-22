-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). The skin itself is Skin.lua, added to ProfessionsForever once ElvUI's Skins sees it
-- loaded; it repaints when ElvUI's media or a setting change.

local NAME, ns = ... ---@type string, ElvUIPFSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME
-- Eltruism's or WindTools' shadows, as the player has them on.
ns.look = LibStub("LibElvLook-1.0") --[[@as LibElvLook]]

P[NAME] = {
    shadow = true,
    font = true,
    opaque = false,
    bars = "xp", -- Bars.styles
    gain = true,
    iconBorders = true,
    allIcons = true,
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ElvUIPFSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ElvUIPFSkinSettings]]
end

---Takes ElvUI's media again and repaints ProfessionsForever while the skin is in use.
function ns.Update()
    ns.Skin.Refresh()
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
end

-- ElvUI's Skins calls this during its own start for an addon already loaded, before any plugin's
-- module, so it is set up as the files load.
local S = E:GetModule("Skins") ---@type ElvUISkins
S:AddCallbackForAddon("ProfessionsForever", NAME, function()
    ns.Skin.Register()
end)

E:RegisterModule(M:GetName())
