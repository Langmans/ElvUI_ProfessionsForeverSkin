--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's media, toolkit and skins,
-- ProfessionsForever's skin system, Eltruism's background pattern and the shadow makers of
-- Eltruism and WindTools where they are loaded. The packager drops what is between the debug
-- markers. tests/ingame_spec.lua runs the same tests on the test client.

local NAME, ns = ... ---@type string, ElvUIPFSkinNamespace
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")

---@param value function|table|string|number|boolean|nil
---@return boolean
local function isFunction(value)
    return type(value) == "function"
end

---@param value table|string|number|boolean|nil
---@return boolean
local function isColor(value)
    return type(value) == "table"
        and type(value.r) == "number"
        and type(value.g) == "number"
        and type(value.b) == "number"
end

function Tests:ElvUIMediaHasTheColoursAndTexturesUsed()
    local m = E.media
    for _, key in ipairs({ "backdropcolor", "backdropfadecolor", "bordercolor", "rgbvaluecolor" }) do
        IsTrue(isColor(m[key]))
    end
    AreEqual("string", type(m.normTex))
    AreEqual(4, #E.TexCoords)
end

function Tests:ElvUIGivesEveryFrameSetTemplateAndCreateShadow()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    IsTrue(isFunction(f.SetTemplate))
    IsTrue(isFunction(f.CreateShadow))
end

function Tests:ElvUIGivesTexturesCreateBackdropAndFramesSetOutside()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    IsTrue(isFunction(f:CreateTexture().CreateBackdrop))
    IsTrue(isFunction(f.SetOutside))
end

function Tests:ElvUIHasTheFontHelpersUsed()
    IsTrue(isFunction(E.CanFlagSlug))
    IsTrue(isFunction(E.SetFontShadow))
end

function Tests:ElvUIHasTheDataBarColoursUsed()
    local colors = E.db.databars.colors --[[@as {experience: ElvUIColor, rested: ElvUIColor}]]
    IsTrue(isColor(colors.experience))
    IsTrue(isColor(colors.rested))
end

function Tests:ElvUIHasTheBoxSkinsUsed()
    local S = E:GetModule("Skins") --[[@as ElvUISkins]]
    IsTrue(isFunction(S.HandleEditBox))
    IsTrue(isFunction(S.HandleCheckBox))
end

function Tests:SharedMediaHasElvUIsGeneralFont()
    AreEqual("string", type(E.Libs.LSM:Fetch("font", E.db.general.font)))
end

function Tests:ProfessionsForeverHasTheSkinSystemUsed()
    local pf = _G.ProfessionsForever
    if not pf then return end
    IsTrue(pf.UI ~= nil)
    local UI = pf.UI --[[@as ProfessionsForeverUI]]
    for _, key in ipairs(ns.Skin.REQUIRED) do
        IsTrue(UI[key] ~= nil)
    end
    IsTrue(ns.Skin.registered)
    IsTrue(UI.skins[NAME] ~= nil)
end

function Tests:ProfessionsForeverHasTheSkillBarAndListPartsUsed()
    local pf = _G.ProfessionsForever
    if not pf then return end
    local UI = pf.UI --[[@as ProfessionsForeverUI]]
    for _, key in ipairs({
        "SetArtBar",
        "SetSkillStrip",
        "RefreshHeader",
        "RefreshSkillBars",
        "UpdateList",
        "RefreshOverview",
        "RefreshProfessions",
    }) do
        IsTrue(isFunction(UI[key]))
    end
    AreEqual("table", type(UI.rows))
end

function Tests:EltruismPutsItsPatternOnTheSkinsBackdrops()
    local eltruism = _G.ElvUI_EltreumUI
    if not eltruism then return end
    if not E.db.ElvUI_EltreumUI.skins.elvui.SetTemplate then return end
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    f:SetTemplate("Transparent")
    IsTrue(f.eltruismbgtexture ~= nil)
end

function Tests:EltruismHasTheShadowSettingsUsed()
    local eltruism = _G.ElvUI_EltreumUI
    if not eltruism then return end
    ---@type EltruismShadowSettings
    local shadow = E.db.ElvUI_EltreumUI.skins.shadow
    AreEqual("boolean", type(shadow.enable))
    AreEqual("number", type(shadow.length))
    IsTrue(isFunction(eltruism.ShadowColor))
end

function Tests:WindToolsHasTheShadowSettingsUsed()
    local windTools = _G.WindTools
    if not windTools then return end
    ---@type WindToolsSkinSettings
    local skins = E.private.WT.skins
    AreEqual("boolean", type(skins.enable))
    AreEqual("boolean", type(skins.shadow))
    IsTrue(isFunction(windTools[1].Modules.Skins.CreateShadow))
end
--@end-debug@
