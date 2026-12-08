local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "ProfessionsForever Skin"
L.DESC = "Adds an ElvUI skin to ProfessionsForever: pick \"ElvUI\" in its own settings (Appearance > Theme). It takes ElvUI's colours, font, borders and backdrops, and follows them when they change."

L.SKIN_NAME = "ElvUI"

L.USE = "Use the ElvUI skin"
L.USE_DESC = "Picks ElvUI in ProfessionsForever's Theme setting, at once, no reload needed. Greyed out while it is the skin already."

L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round ProfessionsForever's windows, while that addon's own shadows are on."
L.font_TITLE = "ElvUI's font"
L.font_DESC = "ProfessionsForever's text in ElvUI's general font and font outline. Off: the font picked in ProfessionsForever's own settings."

L.opaque_TITLE = "Opaque windows"
L.opaque_DESC = "ProfessionsForever's windows and side panels on ElvUI's solid backdrop instead of its transparent one, so a panel over the main window does not show the text under it. ProfessionsForever's background opacity still applies."
L.bars_TITLE = "Skill bars"
L.bars_DESC = "How ProfessionsForever's skill bars look in the skin: flat like ElvUI's data bars, in the experience colour (General > DataBars > Colors) or the value colour, or with ProfessionsForever's animated art."
L.bars_XP = "ElvUI experience colour"
L.bars_VALUE = "ElvUI value colour"
L.bars_ART = "ProfessionsForever's art"
L.gain_TITLE = "Expected skill-ups on the skill bar"
L.gain_DESC = "Past the skill on the bar above the recipes, in ElvUI's rested colour: where the selected recipe's crafts are expected to take it, as ProfessionsForever counts them."
L.iconBorders_TITLE = "Icon borders"
L.iconBorders_DESC = "ElvUI's thin border round ProfessionsForever's icons."
L.allIcons_TITLE = "All icons"
L.allIcons_DESC = "Also the icons ProfessionsForever leaves uncropped (tabs, Overview, the recipe list): cropped as ElvUI's Crop Icons says, and bordered with Icon borders on."

L.REFUSED = "ProfessionsForever's skin system is not what this skin expects (missing: %s); the skin is not added."
-- stylua: ignore end
