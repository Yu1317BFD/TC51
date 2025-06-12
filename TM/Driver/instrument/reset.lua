print("< reset > Load instrument.reset.lua ....")
local reset_module = {}
local tc = require("TestContext.TestContext");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();
local MIX = require("instrument.MIX")
local smu = require("instrument.SMU2901A")


function reset_module.Reset()
    -- MIX.sendRpcCmd("base_board.reset")
    -- MIX.sendRpcCmd("psu010_module.reset")
    -- MIX.sendRpcCmd("psu009_module.reset")
    smu:reset()
    print("Reset Done")
end

print("< reset > Load instrument.reset.lua Success")

return reset_module