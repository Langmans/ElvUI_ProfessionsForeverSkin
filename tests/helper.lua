-- Loaded once by busted before the spec files (see .busted). Reads ElvUI_ProfessionsForeverSkin.toc
-- the way the client does and defines NewClient (tests/wow.lua). busted runs from the repository
-- root, so paths are relative to it.

local sh = require("tests.sh")

local toc = sh.read("ElvUI_ProfessionsForeverSkin.toc")

-- The load order: every file the .toc names, an .xml file standing for the Script files in it, by
-- their path from its folder. Lines between the debug markers are comments to the client but kept
-- by it in development, as here.
TOC_FILES = {}
for line in toc:gmatch("[^\r\n]+") do
    line = line:match("^%s*(.-)%s*$"):gsub("\\", "/")
    if line:match("%.xml$") then
        local folder = line:match("^(.*/)") or ""
        for script in sh.read(line):gmatch('<Script%s+file="([^"]+)"') do
            TOC_FILES[#TOC_FILES + 1] = folder .. script:gsub("\\", "/")
        end
    elseif line ~= "" and not line:match("^#") then
        TOC_FILES[#TOC_FILES + 1] = line
    end
end

dofile("tests/wow.lua")
