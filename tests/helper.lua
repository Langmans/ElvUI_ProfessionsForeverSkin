-- Loaded once by busted before the spec files (see .busted). Reads ElvUI_ProfessionsForeverSkin.toc
-- the way the client does and defines NewClient (tests/wow.lua). busted runs from the repository
-- root, so paths are relative to it.

local sh = require("tests.sh")

local toc = sh.read("ElvUI_ProfessionsForeverSkin.toc")

-- The load order: every file the .toc names. Lines between the debug markers are comments to
-- the client but kept by it in development, as here.
TOC_FILES = {}
for line in toc:gmatch("[^\r\n]+") do
    line = line:match("^%s*(.-)%s*$")
    if line ~= "" and not line:match("^#") then TOC_FILES[#TOC_FILES + 1] = (line:gsub("\\", "/")) end
end

dofile("tests/wow.lua")
