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

L.REFUSED = "ProfessionsForever's skin system is not what this skin expects (missing: %s); the skin is not added."
-- stylua: ignore end
