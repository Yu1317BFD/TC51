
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
    -- "instrument.MIX",
    -- "instrument.MixTestFunction",
    "instrument.ARMCore",
    -- "instrument:Counter53131A",
    "instrument.FNC",
    "instrument:SMU2901A"
};


-- local function InitConnect()
--     local MIX = require("instrument.MIX")
--     MIX.connectRpc()
-- end

------------------------Init HardWare-----------------------------------------
-- InitConnect()

-- local arm = require("instrument.ARMCore");
-- local status = arm.open(config.ARM_PORT, CONFIG.ARM_SETTING);
-- if not status then
--     tmPlugin.ShowMsgAssert(-1, "Slot" .. args.id .. " ARMCore Open Fail");
-- end




-- local deviceName = "SMU2901A_deviceName"

-- local SMU2901A = require("instrument.SMU2901A")
-- local smu = SMU2901A:new() 
-- smu:init()
-- local status
-- status = smu:openEx(CONFIG.INS_ADDR[deviceName])
-- if not status then
--     tmPlugin.ShowMsgAssert(-100, "Slot" .. args.id .. " " .. deviceName .. " Open Fail")
-- end





local deviceName = "SMU2901A_deviceName"

local insModule = require("instrument.SMU2901A")
local smu = insModule:new(deviceName)
local status
status = smu:open(CONFIG.INS_ADDR[deviceName])
if not status then
    tmPlugin.ShowMsgAssert(-100, "Slot" .. args.id .. " " .. deviceName .. " Open Fail")
end
print("device identification", smu:info())
-- smu:setDetectString("\n")





-- for _, mod in ipairs(device_list) do
--     if mod:find(":") then
--         local insModule = require(mod:gsub(":", "."));
--         for _, deviceName in pairs(insModule.nameList) do
--             local newIns = insModule:new(deviceName)
--             -- local status = newIns:open(CONFIG.INS_ADDR[deviceName])
--             local status
--             if string.find(deviceName,"RF52832") then
--                 status = newIns:openByComName(CONFIG.INS_ADDR[deviceName])
--             elseif string.find(deviceName,"ICATFT") and stationStage == "ML" then
--                 print("Skip open:",deviceName)
--                 status = true
--             else
--                 -- common.pingDevice(CONFIG.INS_ADDR[deviceName])
--                 status = newIns:open(CONFIG.INS_ADDR[deviceName])
--             end
--             if not status then
--                 tmPlugin.ShowMsgAssert(-100, "Slot" .. args.id .. " " .. deviceName .. " Open Fail");
--             end
--         end

--     end
-- end


print("< device_list > Load default devices.lua Success")

-- print("< device_list222222222 > Load default devices.lua Success")
return device_list