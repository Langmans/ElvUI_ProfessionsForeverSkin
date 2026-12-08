-- The ElvUI skin in ProfessionsForever's own skin system: registered next to its skins, painting
-- its frames on ElvUI templates, its colours, font, icons and bars, the shadows, the options page.

local function rgb(c)
    return { c.r, c.g, c.b }
end

describe("registering", function()
    it("adds an ElvUI skin and painter, keyed by the folder name, once in the Theme list", function()
        local c = NewClient()
        local skin = assert(c:Skin())
        assert.are.equal("ElvUI", skin.name)
        assert.are.equal(c.NAME, skin.painter)
        assert.is_table(c.pfUI.painters[c.NAME])
        assert.is_true(skin.available())
        local seen = 0
        for _, key in ipairs(c.pfUI.skinOrder) do
            if key == c.NAME then seen = seen + 1 end
        end
        assert.are.equal(1, seen)
        assert.are.same({}, c.errors)
        assert.are.equal(c.NAME, c.registered)
    end)

    it("is keyed by whatever folder it is loaded from", function()
        local c = NewClient({ name = "Tester" })
        assert.is_table(c.pfUI.skins.Tester)
        assert.are.equal("Tester", c.plugin)
    end)

    it("does nothing without ProfessionsForever", function()
        local c = NewClient({ pf = false })
        assert.are.same({}, c.errors)
        assert.is_nil(c.ns.Skin.registered)
    end)

    it("reports a skin system it does not know, and leaves it alone", function()
        for _, missing in ipairs({
            "AddPainter",
            "skins",
            "skinOrder",
            "ApplySkin",
            "Opt",
            "SetOpt",
            "TrimIcon",
            "Text",
        }) do
            local c = NewClient({ pfMissing = missing })
            assert.are.equal(1, #c.errors, missing)
            assert.matches(missing, c.errors[1])
            assert.is_nil(c.pfUI.skins and c.pfUI.skins[c.NAME])
        end
    end)

    it("repaints at login when ElvUI was the saved skin, and not otherwise", function()
        local saved = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        assert.are.equal(1, saved.applied)
        local other = NewClient()
        assert.are.equal(0, other.applied)
    end)
end)

describe("painting", function()
    local c, E
    before_each(function()
        c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        E = c.E
    end)

    it("puts a window on ElvUI's transparent template under it, at ProfessionsForever's opacity", function()
        local f = c:NewFrame("window", true)
        local b = assert(c:BackdropOf(f))
        assert.is_nil(f.backdrop)
        assert.is_false(f.libBacking.shown)
        assert.are.equal("Transparent", b.template)
        assert.are.equal(f, b.allPoints)
        assert.are.equal(f.level - 1, b.level)
        assert.is_false(b.mouse)
        assert.are.equal(0.8 * 0.96, b.backdropColor[4])
        assert.are.same({ 0, 0, 0, 1 }, b.borderColor)
        assert.is_true(b.shown)
    end)

    it("puts a window on ElvUI's default template with opaque windows on, still at the opacity", function()
        local f = c:NewFrame("window")
        local panel = c:NewFrame("panel")
        c:Set("opaque", true)
        local b = c:BackdropOf(f)
        assert.are.equal("Default", b.template)
        assert.are.equal(0.96, b.backdropColor[4])
        assert.are.equal("Transparent", c:BackdropOf(panel).template, "panels in a window stay see-through")
        local back = E.media.backdropcolor
        assert.are.same({ back.r, back.g, back.b, 1 }, c:Skin().window.bg)
        c:Set("opaque", false)
        assert.are.equal("Transparent", b.template)
        assert.are.equal(0.8 * 0.96, b.backdropColor[4])
    end)

    it("puts panels on the transparent template, buttons and boxes on the default one", function()
        assert.are.equal("Transparent", c:BackdropOf(c:NewFrame("panel")).template)
        assert.are.equal("Default", c:BackdropOf(c:NewFrame("button", false, "Button")).template)
        assert.are.equal("Default", c:BackdropOf(c:NewFrame("input")).template)
        local p = c:BackdropOf(c:NewFrame("panel"))
        assert.are.equal(0.8, p.backdropColor[4])
    end)

    it("keeps one backdrop per frame however often it is painted", function()
        local f = c:NewFrame("panel")
        local b = c:BackdropOf(f)
        c.pfUI:ApplySkin()
        assert.are.equal(b, c:BackdropOf(f))
        assert.are.equal(1, #f.children)
    end)

    it("lights a focused box's border in the value colour", function()
        local f = c:NewFrame("input")
        f.libFocus = true
        c.pfUI:Reskin(f)
        local v = E.media.rgbvaluecolor
        assert.are.same({ v.r, v.g, v.b, 1 }, c:BackdropOf(f).borderColor)
    end)

    it("gives way to another skin: its backdrop hidden, the flat one back", function()
        local f = c:NewFrame("window", true)
        c:PickSkin("dark")
        assert.is_false(c:BackdropOf(f).shown)
        assert.are.same({ flat = true }, f.backdrop)
        c:PickSkin(c.NAME)
        assert.is_true(c:BackdropOf(f).shown)
        assert.is_nil(f.backdrop)
    end)

    it("leaves a frame it never painted alone when another skin takes over", function()
        c:PickSkin("dark")
        local f = c:NewFrame("panel")
        assert.is_nil(c:BackdropOf(f))
        assert.are.same({ flat = true }, f.backdrop)
    end)
end)

describe("buttons", function()
    local c, E, b, v
    before_each(function()
        c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        E = c.E
        b = c:NewFrame("button", false, "Button")
        v = E.media.rgbvaluecolor
    end)

    it("mark the selected one with the value colour, border and a faint fill", function()
        c.pfUI.SetSelected(b, true)
        local bd = c:BackdropOf(b)
        assert.are.same({ v.r, v.g, v.b, 1 }, bd.borderColor)
        local bg = E.media.backdropcolor
        assert.are.same(
            { bg.r * 0.75 + v.r * 0.25, bg.g * 0.75 + v.g * 0.25, bg.b * 0.75 + v.b * 0.25, 1 },
            bd.backdropColor
        )
        assert.is_nil(b.flatSelected)
        c.pfUI.SetSelected(b, false)
        assert.are.same({ 0, 0, 0, 1 }, bd.borderColor)
        assert.are.same({ bg.r, bg.g, bg.b, 1 }, bd.backdropColor)
    end)

    it("light under the pointer, and stay lit when selected", function()
        local bd = c:BackdropOf(b)
        c.pfUI.SetHover(b, true)
        assert.are.same({ v.r, v.g, v.b, 1 }, bd.borderColor)
        assert.is_nil(b.flatHover)
        c.pfUI.SetHover(b, false)
        assert.are.same({ 0, 0, 0, 1 }, bd.borderColor)
        c.pfUI.SetSelected(b, true)
        c.pfUI.SetHover(b, false)
        assert.are.same({ v.r, v.g, v.b, 1 }, bd.borderColor)
    end)

    it("do not light while disabled", function()
        b.enabled = false
        c.pfUI.SetHover(b, true)
        assert.are.same({ 0, 0, 0, 1 }, c:BackdropOf(b).borderColor)
    end)

    it("are left to ProfessionsForever when not painted by the skin", function()
        c:PickSkin("dark")
        local other = c:NewFrame("button", false, "Button")
        c:PickSkin(c.NAME)
        local plain = { selected = nil }
        c.pfUI.SetSelected(plain, true)
        assert.is_true(plain.flatSelected)
        c.pfUI.SetHover(plain, true)
        assert.is_true(plain.flatHover)
        assert.is_table(c:BackdropOf(other))
    end)
end)

describe("boxes, bars, colours and font", function()
    it("hands edit and check boxes to ElvUI's skins, once, and asks for a reload to undo it", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local eb = c.pfUI:SkinInput(c.Frame("EditBox", UIParent), "editbox")
        local cb = c.pfUI:CheckBox(UIParent)
        c.pfUI:ApplySkin()
        assert.are.equal("HandleEditBox", eb.handled)
        assert.are.equal(1, eb.handledTimes)
        assert.are.equal("HandleCheckBox", cb.handled)
        assert.are.equal(1, cb.handledTimes)
        assert.is_true(eb.libPainted)
        assert.is_true(c:Skin().needsReload)
    end)

    it("leaves boxes alone under another skin", function()
        local c = NewClient()
        local eb = c.pfUI:SkinInput(c.Frame("EditBox", UIParent), "editbox")
        assert.is_nil(eb.handled)
        assert.is_nil(c:Skin().needsReload)
    end)

    it("puts ElvUI's status bar texture on bars while it is the skin", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local bar = c.pfUI:SkinBar(c.Frame("StatusBar", UIParent))
        assert.are.equal(c.E.media.normTex, bar.barTexture)
        c:PickSkin("dark")
        assert.are.equal("WHITE8x8", bar.barTexture)
    end)

    it("takes ElvUI's value colour as the accent", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        assert.are.same(rgb(c.E.media.rgbvaluecolor), c.pfUI:GetAccent())
    end)

    it("takes ElvUI's colours for what ProfessionsForever draws itself", function()
        local c = NewClient()
        local m, skin = c.E.media, c:Skin()
        local fade, back, border = m.backdropfadecolor, m.backdropcolor, m.bordercolor
        assert.are.same({ fade.r, fade.g, fade.b, fade.a }, skin.window.bg)
        assert.are.same({ back.r, back.g, back.b, 1 }, skin.panel.bg)
        assert.are.same({ back.r, back.g, back.b, 1 }, skin.button.bg)
        assert.are.same({ border.r, border.g, border.b, 1 }, skin.window.border)
        assert.are.same(rgb(m.rgbvaluecolor), skin.accent)
        assert.are.same({ back.r, back.g, back.b }, skin.backing)
    end)

    local FONT = "Interface\\SharedMedia\\font\\PT Sans Narrow"
    local OWN_SHADOW = { color = { 0, 0, 0, 1 }, offset = { 1, -1 } }
    local NO_SHADOW = { color = { 0, 0, 0, 0 }, offset = { 0, 0 } }

    it("takes ElvUI's general font and outline, or leaves the font to ProfessionsForever", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local fs = c.pfUI:Text(UIParent)
        assert.are.same({ FONT, 12, "OUTLINESLUG" }, fs.font)
        assert.are.same(NO_SHADOW, fs.textShadow, "an outline without ProfessionsForever's drop shadow")
        c:Set("font", false)
        assert.are.same({ "Fonts\\FRIZQT__.TTF", 12, "" }, fs.font)
        assert.are.same(OWN_SHADOW, fs.textShadow)
        assert.is_false(c:Db().font)
    end)

    it("turns ElvUI's outline setting into font flags and a shadow, as ElvUI does", function()
        local cases = {
            { style = "OUTLINE", slug = false, flags = "OUTLINE", shadow = NO_SHADOW },
            { style = "NONE", flags = "SLUG", shadow = NO_SHADOW },
            { style = "SHADOW", flags = "", shadow = { color = { 0, 0, 0, 1 }, offset = { 1, -1 } } },
            { style = "SHADOWOUTLINE", flags = "OUTLINE", shadow = { color = { 0, 0, 0, 0.6 }, offset = { 1, -1 } } },
            { style = "THICKOUTLINE", flags = "THICKOUTLINE", shadow = NO_SHADOW },
        }
        for _, case in ipairs(cases) do
            local c =
                NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", fontStyle = case.style, fontSlug = case.slug })
            local fs = c.pfUI:Text(UIParent)
            assert.are.same({ FONT, 12, case.flags }, fs.font, case.style)
            assert.are.same(case.shadow, fs.textShadow, case.style)
        end
    end)

    it("gives the texts ProfessionsForever's own shadow back under another skin", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local fs = c.pfUI:Text(UIParent)
        c.pfUI.SetOpt("skin", "forever")
        c.pfUI:ApplySkin()
        assert.are.same(OWN_SHADOW, fs.textShadow)
        c:Skin()
        local other = c.pfUI:Text(UIParent)
        assert.are.same(OWN_SHADOW, other.textShadow, "made while another skin is on")
    end)
end)

describe("icons", function()
    local TRIM = { 0.08, 0.92, 0.08, 0.92 }

    local function icon(c)
        return c.Texture(UIParent)
    end

    it("are cut as ElvUI's Crop Icons setting says while it is the skin, else as before", function()
        local c = NewClient()
        c.E.TexCoords = { 0.04, 0.96, 0.04, 0.96 }
        local a = icon(c)
        c.pfUI.TrimIcon(a)
        assert.are.same(TRIM, a.coords)
        c:PickSkin(c.NAME)
        assert.are.same(c.E.TexCoords, a.coords)
        local b = icon(c)
        c.pfUI.TrimIcon(b)
        assert.are.same(c.E.TexCoords, b.coords)
        c:PickSkin("dark")
        assert.are.same(TRIM, a.coords)
        assert.are.same(TRIM, b.coords)
    end)

    it("are cut again when ElvUI's media change", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local a = icon(c)
        c.pfUI.TrimIcon(a)
        c.E.TexCoords = { 0, 1, 0, 1 }
        c.E:UpdateMedia()
        assert.are.same({ 0, 1, 0, 1 }, a.coords)
    end)
end)

describe("following ElvUI", function()
    it("repaints with the new colours after ElvUI reads its media, while it is the skin", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin" })
        local f = c:NewFrame("window", true)
        c.E.media.bordercolor = { r = 1, g = 0, b = 0 }
        local before = c.applied
        c.E:UpdateMedia()
        assert.are.equal(before + 1, c.applied)
        assert.are.same({ 1, 0, 0, 1 }, c:Skin().window.border)
        assert.are.same({ 1, 0, 0, 1 }, c:BackdropOf(f).borderColor)
    end)

    it("only updates its colours while another skin is on, and ignores SharedMedia's news", function()
        local c = NewClient()
        c.E.media.bordercolor = { r = 1, g = 0, b = 0 }
        c.E:UpdateMedia()
        assert.are.equal(0, c.applied)
        assert.are.same({ 1, 0, 0, 1 }, c:Skin().window.border)
        c.E.media.bordercolor = { r = 0, g = 1, b = 0 }
        c.E:UpdateMedia("font")
        assert.are.same({ 1, 0, 0, 1 }, c:Skin().window.border)
    end)
end)

describe("shadows", function()
    it("go round windows with Eltruism's shadows on, in its length and colour", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", eltruism = true })
        local b = c:BackdropOf(c:NewFrame("window", true))
        assert.are.equal(4, b.shadow.length)
        assert.is_true(b.shadow.colored)
        assert.is_true(b.shadow.shown)
        assert.is_nil(c:BackdropOf(c:NewFrame("panel")).shadow)
    end)

    it("are WindTools' when Eltruism's are off and WindTools' skins and shadows are on", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", eltruism = false, windtools = true })
        assert.is_true(c:BackdropOf(c:NewFrame("window")).shadow.wind)
        local none = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", windtools = true, windtoolsShadow = false })
        assert.is_nil(none:BackdropOf(none:NewFrame("window")).shadow)
        local off = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", windtools = false })
        assert.is_nil(off:BackdropOf(off:NewFrame("window")).shadow)
    end)

    it("hide with the switch off, and come back with it on", function()
        local c = NewClient({ pfSkin = "ElvUI_ProfessionsForeverSkin", eltruism = true })
        local b = c:BackdropOf(c:NewFrame("window"))
        c:Set("shadow", false)
        assert.is_false(b.shadow.shown)
        c:Set("shadow", true)
        assert.is_true(b.shadow.shown)
    end)
end)

describe("options", function()
    it("has a page under ElvUI's options with the use button and the switches", function()
        local c = NewClient()
        local page = c:LoadOptions()
        assert.are.equal("ProfessionsForever Skin", page.name)
        assert.are.equal("description", page.args.desc.type)
        assert.are.equal("toggle", page.args.font.type)
        assert.is_true(page.get({ "font" }))
        assert.is_true(page.get({ "shadow" }))
    end)

    it("picks the skin with the use button, greyed out once it is the skin", function()
        local c = NewClient()
        local use = c:Option("use")
        assert.is_false(use.disabled())
        use.func()
        assert.are.equal(c.NAME, c.pfSaved.skin)
        assert.are.equal(1, c.applied)
        assert.is_true(use.disabled())
    end)

    it(
        "greys out the use button without ProfessionsForever, and the shadow switch without Eltruism or WindTools",
        function()
            local c = NewClient({ pf = false })
            assert.is_true(c:Option("use").disabled())
            assert.is_true(c:Option("shadow").disabled())
            local with = NewClient({ eltruism = false })
            assert.is_false(with:Option("shadow").disabled())
        end
    )

    it("does not repaint for a setting while another skin is on", function()
        local c = NewClient()
        c:Set("font", false)
        assert.are.equal(0, c.applied)
    end)

    it("is left out without ElvUI_Options", function()
        local c = NewClient({ noOptions = true })
        assert.is_function(c.optionsCallback)
    end)
end)
