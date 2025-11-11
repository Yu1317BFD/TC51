print("< reset > Load instrument.reset.lua ....")
local reset_module = {}
local tc = require("TestContext.TestContext");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();
local time_utils = require("utils.time_utils")

-- local MIX = require("instrument.MIX")
local ARM = require("instrument.ARMCore")
-- local smu = require("instrument.SMU2901APy")
-- local dmm = require("instrument:DMM34470A")
-- local FNC = require("instrument.FNC")
-- local smu = require("instrument.SMU2901A")


function reset_module.Reset()
    -- MIX.sendRpcCmd("base_board.reset")
    -- MIX.sendRpcCmd("psu010_module.reset")
    -- MIX.sendRpcCmd("psu009_module.reset")
    -- smu:reset()
    -- FNC.close()
    ARM.SetIO({param1="DISCONNECT_ALL",timeout=3000})
    -- time_utils.delay(100)
    -- smu.enableOutput("OFF")
    print("Reset Done")
end




print("< reset > Load instrument.reset.lua Success")

return reset_module