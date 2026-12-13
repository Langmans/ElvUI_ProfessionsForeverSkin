-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has the skin's registration and whether it is picked, in a tab under the folder name", function()
        NewClient({ name = "Tester" })
        assert.are.same({ "Tester: skin~registered with ProfessionsForever, not picked" }, lines)
        lines = {}
        NewClient({ name = "Tester", pfSkin = "Tester" })
        assert.are.same({ "Tester: skin~registered with ProfessionsForever, picked" }, lines)
    end)

    it("says what ProfessionsForever lacks", function()
        NewClient({ pfMissing = "AddPainter" })
        assert.are.same({ "ElvUI_ProfessionsForeverSkin: WARN~skin~ProfessionsForever lacks: AddPainter" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_ProfessionsForeverSkin: skin~a || b ≈8 100%" }, lines)
    end)
end)
