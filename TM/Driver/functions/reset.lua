print("< reset > Load instrument.reset.lua ....")
local reset_module = {}
local tc = require("TestContext.TestContext");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();
-- local mix = require("instrument.MIX")


function reset_module.Reset()
	print("reset all module")
	-- mix.sendRpcCmd("fpc.reset_all_module")
end

print("< reset > Load instrument.reset.lua Success")

return reset_module