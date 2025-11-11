
--===========================--
-- add devices here. device name must be file suffix of ".lua" where places in "Driver\functions"
--===========================--
print("< device_list > Load default devices.lua ...")
require("functions.callback")
local tc = require("TestContext.TestContext");
local TConfig = require("TestContext.TestConfig");
local time_utils = require("utils.time_utils");
local common = require("utils.common")
local tmPlugin = require("TestContext.TMPlugin");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();
local device_list = {
    "TestContext.TMSync",
    "functions.Global",
    "functions.calibration",
    -- "instrument.DUT",
    -- "instrument:RF52832"
    -- "instrument.ARMCore",
    -- "instrument.SST",
    -- "instrument:visaClient",
    -- "instrument:DMM34470A",
    -- "instrument.SMU2901APy",
    -- -- "instrument.FNC",
    -- "instrument:VSCreator"
};


-- local function InitConnect()
--     local MIX = require("instrument.MIX")
--     MIX.connectRpc()
-- end

------------------------Init HardWare-----------------------------------------
-- InitConnect()

-- local arm = require("instrument.ARMCore");
-- local status = arm.open(CONFIG.ARM_PORT, CONFIG.ARM_SETTING);
-- if not status then
--     tmPlugin.ShowMsgAssert(-1, "Slot" .. args.id .. " ARMCore Open Fail");
-- end

-- local sst = require("instrument.SST");
-- local status = sst.open(CONFIG.SST_PORT, CONFIG.SST_SETTING);
-- if not status then
--     tmPlugin.ShowMsgAssert(-1, "Slot" .. args.id .. " SST Open Fail");
-- end


for _, mod in ipairs(device_list) do
    if mod:find(":") then
        local insModule = require(mod:gsub(":", "."));
        for _, deviceName in pairs(insModule.nameList) do
            print("DDDDDDDDDDDDDDDDDDDDd"..deviceName)
            local newIns = insModule:new(deviceName)
            local status = nil
            if string.find(deviceName,"visa") then
                newIns:_startServer()
                time_utils.delay(1000)
                newIns:_startPyVisaClient()
            elseif string.find(deviceName,"RF52832") then
                status = newIns:openByComName(CONFIG.INS_ADDR[deviceName])
            else
                status = newIns:open(CONFIG.INS_ADDR[deviceName])
            end
            if not status then
                tmPlugin.ShowMsgAssert(-100, "Slot" .. args.id .. " " .. deviceName .. " Open Fail");
            end
        end

    end
end


-- local smu = require("instrument.SMU2901APy")
-- smu.open({param1="smu",param2="USB0::10893::36865::MY61390571::0::INSTR"})
-- smu.enableOutput("OFF")

local resetModule =  require("instrument.reset")
resetModule.Reset()

print("< device_list > Load default devices.lua Success")

-- print("< device_list222222222 > Load default devices.lua Success")
return device_list