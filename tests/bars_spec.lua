-- ProfessionsForever's skill bars and icons under the skin, with the plugin's settings for them.

local SKIN = "ElvUI_ProfessionsForeverSkin"
local XP, RESTED = { 0, 0.4, 1, 0.8 }, { 1, 0, 1, 0.4 }

---A client with the skin in use and ProfessionsForever's window built.
---@param opts table?
---@return table client, table window
local function skinned(opts)
    opts = opts or {}
    opts.pfSkin = opts.pfSkin or SKIN
    local c = NewClient(opts)
    return c, c.pfUI:BuildWindow()
end

describe("skill bars", function()
    it("are flat in ElvUI's status bar texture and experience colour by default, without the art", function()
        local _, f = skinned()
        for _, part in ipairs({ f.rank, f.card }) do
            local bar = part.flat and part.flat.bar or part.bar
            assert.are.same(XP, bar.barColor)
            assert.are.equal("Interface\\ElvUI\\NormTex", bar.barTexture)
        end
        assert.is_nil(f.rank.art.key)
        assert.is_nil(f.card.art.key)
    end)

    it("sit on ElvUI's transparent backdrop, gone under another skin", function()
        local c, f = skinned()
        local backdrop = c.ns.Bars.BackdropOf(f.card.bar)
        assert.are.equal("Transparent", backdrop.template)
        assert.are.equal(f.card.bar, backdrop.outside)
        assert.is_true(backdrop.shown)
        c:PickSkin("dark")
        assert.is_false(backdrop.shown)
    end)

    it("take ElvUI's value colour with that setting", function()
        local c, f = skinned()
        c:Set("bars", "value")
        local v = c.E.media.rgbvaluecolor
        assert.are.same({ v.r, v.g, v.b, 1 }, f.card.bar.barColor)
    end)

    it("keep ProfessionsForever's art and colours with the art setting, and under another skin", function()
        local c, f = skinned({ db = { bars = "art" } })
        assert.are.equal(185, f.rank.art.key)
        assert.are.same({ 0.95, 0.55, 0.2 }, f.rank.flat.bar.barColor)
        assert.is_false(c.ns.Bars.BackdropOf(f.card.bar).shown)
        local other, g = skinned({ pfSkin = "forever" })
        assert.are.equal(164, g.card.art.key)
        assert.are.same({ 0.8, 0.45, 0.2 }, g.card.bar.barColor)
        assert.is_nil(other.ns.Bars.BackdropOf(g.card.bar))
    end)

    it("go back to ProfessionsForever's when another skin is picked", function()
        local c, f = skinned()
        c:PickSkin("dark")
        assert.are.equal(185, f.rank.art.key)
        assert.are.same({ 0.95, 0.55, 0.2 }, f.rank.flat.bar.barColor)
    end)
end)

describe("expected skill-ups", function()
    ---The selected recipe, crafted `crafts` times (nil: none to count).
    local function pick(c, f, crafts)
        c.pfUI.SetSkillStrip(f.strip, 2549, c.header.level, crafts)
    end

    it("stand past the skill on the header's bar, in ElvUI's rested colour", function()
        local c, f = skinned()
        pick(c, f, 3)
        local gain = c.ns.Bars.Gain()
        assert.is_true(gain.shown)
        assert.are.same(RESTED, gain.color)
        -- 300 wide for 150 skill: two per point, from 130 to 133.
        assert.are.same({ "LEFT", f.rank.flat.bar, "LEFT", 260, 0 }, gain.point)
        assert.are.equal(6, gain.width)
    end)

    it("stop at the end of the bar", function()
        local c, f = skinned()
        c.header.level = 148
        c.pfUI:RefreshHeader()
        pick(c, f, 5)
        assert.are.equal(4, c.ns.Bars.Gain().width)
    end)

    it("go with nothing to count, on the Overview, with the setting off, and under another skin", function()
        local c, f = skinned()
        pick(c, f, 3)
        pick(c, f, nil)
        assert.is_false(c.ns.Bars.Gain().shown)
        pick(c, f, 3)
        c.header.page = "overview"
        c.pfUI:RefreshHeader()
        assert.is_false(c.ns.Bars.Gain().shown)
        c.header.page = "recipes"
        c.pfUI:RefreshHeader()
        assert.is_true(c.ns.Bars.Gain().shown)
        c:Set("gain", false)
        assert.is_false(c.ns.Bars.Gain().shown)
        c:Set("gain", true)
        c:PickSkin("dark")
        assert.is_false(c.ns.Bars.Gain().shown)
    end)

    it("wait for the window", function()
        local c = NewClient({ pfSkin = SKIN })
        c.pfUI.SetSkillStrip({}, 2549, 130, 3)
        assert.is_nil(c.ns.Bars.Gain())
    end)
end)

describe("icon borders", function()
    it("go round the icons ProfessionsForever crops, off with the setting or another skin", function()
        local c = NewClient({ pfSkin = SKIN })
        local icon = c.Texture(UIParent)
        c.pfUI.TrimIcon(icon)
        assert.is_true(icon.backdrop.shown)
        assert.are.equal("Default", icon.backdrop.template)
        c:Set("iconBorders", false)
        assert.is_false(icon.backdrop.shown)
        c:Set("iconBorders", true)
        assert.is_true(icon.backdrop.shown)
        c:PickSkin("dark")
        assert.is_false(icon.backdrop.shown)
    end)

    it("are not made under another skin", function()
        local c = NewClient()
        local icon = c.Texture(UIParent)
        c.pfUI.TrimIcon(icon)
        assert.is_nil(icon.backdrop)
    end)
end)

describe("all icons", function()
    it("crop and border the window's other icons, the recipe list's as it grows", function()
        local c, f = skinned()
        local crop = c.E.TexCoords
        for _, icon in ipairs({ f.tab.icon, f.card.icon, c.pfUI.rows[1].icon }) do
            assert.are.same(crop, icon.coords)
            assert.is_true(icon.backdrop.shown)
        end
        assert.are.same({ 0, 1, 0, 1 }, f.wide.icon.coords, "not square: not an icon")
        assert.is_nil(f.wide.icon.backdrop)
        c.pfUI:UpdateList(3)
        assert.are.same(crop, c.pfUI.rows[3].icon.coords)
    end)

    it("are found on the cards and tabs ProfessionsForever makes after the window shows", function()
        local c = skinned()
        c.pfUI:RefreshOverview()
        c.pfUI:RefreshProfessions()
        local f = c.pfUI.frame
        assert.are.same(c.E.TexCoords, f.lateCard.icon.coords)
        assert.are.same(c.E.TexCoords, f.lateTab.icon.coords)
    end)

    it("are put back as they were with the setting off or another skin", function()
        local c = NewClient({ pfSkin = SKIN })
        local f = c.pfUI:BuildWindow()
        f.card.icon.coords = { 0.07, 0.93, 0.07, 0.93 }
        c:Set("allIcons", false)
        c:Set("allIcons", true)
        assert.are.same(c.E.TexCoords, f.card.icon.coords)
        c:Set("allIcons", false)
        assert.are.same({ 0, 1, 0, 1 }, f.card.icon.coords, "the crop it had before the skin")
        assert.is_false(f.card.icon.backdrop.shown)
        c:Set("allIcons", true)
        c:PickSkin("dark")
        assert.are.same({ 0, 1, 0, 1 }, f.tab.icon.coords)
        assert.is_false(f.tab.icon.backdrop.shown)
    end)

    it("leave the window alone under another skin", function()
        local _, f = skinned({ pfSkin = "forever" })
        assert.are.same({ 0, 1, 0, 1 }, f.tab.icon.coords)
        assert.is_nil(f.tab.icon.backdrop)
    end)
end)

describe("bar and icon options", function()
    it("are on the page: the bar style as a choice, the rest as switches", function()
        local c = NewClient()
        local bars = c:Option("bars")
        assert.are.equal("select", bars.type)
        assert.are.same(
            { "art", "value", "xp" },
            (function()
                local keys = {}
                for k in pairs(bars.values) do
                    keys[#keys + 1] = k
                end
                table.sort(keys)
                return keys
            end)()
        )
        assert.are.equal("xp", c:Db().bars)
        for _, key in ipairs({ "gain", "iconBorders", "allIcons" }) do
            assert.are.equal("toggle", c:Option(key).type, key)
            assert.is_true(c:Db()[key], key)
        end
    end)
end)
