-- ProfessionsForever's icons under the skin: cropped as ElvUI's Crop Icons setting says and, with
-- the iconBorders setting, ElvUI's border round them (as S:HandleIcon does). Two kinds: the icons
-- ProfessionsForever crops itself (its TrimIcon, replaced), and with the allIcons setting the rest,
-- found as the `icon` textures of the frames in the windows it paints.

local _, ns = ... ---@type string, ElvUIPFSkinNamespace
local E = ElvUI[1]

local Icons = {}
ns.Icons = Icons

-- A texture smaller than this, or not square, is art rather than an icon.
local MIN_SIZE = 14

-- The icons ProfessionsForever crops, and the ones found on its windows with the crop they had.
-- Weak keys.
---@type table<Texture, boolean>
local trimmed = setmetatable({}, { __mode = "k" })
---@type table<Texture, number[]>
local found = setmetatable({}, { __mode = "k" })
-- The windows painted, searched for icons. Weak keys.
---@type table<Frame, boolean>
local windows = setmetatable({}, { __mode = "k" })

local ownTrim ---@type fun(texture: Texture) ProfessionsForever's own icon cropping
local UI ---@type ProfessionsForeverUI

---@return boolean
local function inUse()
    return ns.Skin.InUse()
end

---ElvUI's border round an icon while `on`, made the first time.
---@param texture Texture
---@param on boolean
local function border(texture, on)
    on = on and ns.db().iconBorders == true
    if on and not texture.backdrop then texture:CreateBackdrop() end
    if texture.backdrop then texture.backdrop:SetShown(on) end
end

---An icon ProfessionsForever crops: ElvUI's crop and border in the skin, else its own crop.
---@param texture Texture
local function trim(texture)
    local on = inUse()
    if on then
        texture:SetTexCoord(unpack(E.TexCoords))
    else
        ownTrim(texture)
    end
    border(texture, on)
end

---An icon found on a window: ElvUI's crop and border with allIcons, else the crop it had.
---@param texture Texture
local function dress(texture)
    local on = inUse() and ns.db().allIcons == true
    if on then
        texture:SetTexCoord(unpack(E.TexCoords))
    else
        texture:SetTexCoord(unpack(found[texture]))
    end
    border(texture, on)
end

---Whether a frame's `icon` field is an icon texture not yet known.
---@param icon table
---@return boolean
local function newIcon(icon)
    if type(icon) ~= "table" or not icon.IsObjectType or not icon:IsObjectType("Texture") then return false end
    ---@cast icon Texture
    if trimmed[icon] or found[icon] then return false end
    local w, h = icon:GetSize()
    return w >= MIN_SIZE and w == h
end

---Finds and dresses the new icons in the frames given and the frames in them.
---@param ... Frame
local function search(...)
    for i = 1, select("#", ...) do
        local frame = select(i, ...) ---@type Frame
        local icon = frame.icon
        if icon and newIcon(icon) then
            found[icon] = { icon:GetTexCoord() }
            dress(icon)
        end
        search(frame:GetChildren())
    end
end

---Searches a window now, while allIcons is on, and every time it shows.
---@param window Frame
function Icons.Watch(window)
    if windows[window] then return end
    windows[window] = true
    window:HookScript("OnShow", Icons.Search)
    Icons.Search(window)
end

---Finds the new icons on a window, while the skin is in use with allIcons on.
---@param window Frame
function Icons.Search(window)
    if inUse() and ns.db().allIcons then search(window) end
end

---After every ApplySkin and a setting: every icon dressed for the skin now in use.
function Icons.Restyle()
    for texture in pairs(trimmed) do
        trim(texture)
    end
    for texture in pairs(found) do
        dress(texture)
    end
    for window in pairs(windows) do
        Icons.Search(window)
    end
end

---ProfessionsForever's TrimIcon, now: the icon kept to dress again on a skin change.
---@param texture Texture
local function trimIcon(texture)
    trimmed[texture] = true
    trim(texture)
end

---The recipe list's rows, searched as the list grows.
local function searchRows()
    if not (inUse() and ns.db().allIcons) then return end
    for _, row in ipairs(UI.rows) do
        search(row)
    end
end

---The main window, searched again after ProfessionsForever made what it makes once the window
---shows: the Overview's cards, the profession tabs.
local function searchMain()
    if UI.frame then Icons.Search(UI.frame) end
end

-- What of ProfessionsForever's UI makes icons after its window shows.
local REFRESHERS = { "RefreshOverview", "RefreshProfessions" }

---Takes over ProfessionsForever's TrimIcon and watches its recipe list, tabs and Overview.
---@param pfUI ProfessionsForeverUI
function Icons.Hook(pfUI)
    UI = pfUI
    ownTrim, UI.TrimIcon = UI.TrimIcon, trimIcon
    if UI.UpdateList and UI.rows then hooksecurefunc(UI, "UpdateList", searchRows) end
    for _, name in ipairs(REFRESHERS) do
        if UI[name] then hooksecurefunc(UI, name, searchMain) end
    end
end
