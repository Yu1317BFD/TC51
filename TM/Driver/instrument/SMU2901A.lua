local UnitUtil = require("utils.UnitUtil")
local time_utils = require("utils.time_utils")
local ZmqDevice = require("console.ZmqDevice")

local SMU2901A = ZmqDevice:inherit()
SMU2901A.type = "libTcp"
SMU2901A.nameList = {
    SMU2901A = "SMU2901A_deviceName"
}

function SMU2901A:new(deviceName)
    local instance = ZmqDevice:new(deviceName, "libTcp")
    setmetatable(instance, self)
    self.__index = self
    return instance
end

-- function SMU2901A:init()
--     self.type = 'libTcp'
--     self.instance = ZmqDevice:new("SMU2901A_deviceName", self.type)
-- end

-- function SMU2901A:openEx(ip, port)
--     return self.instance:open("tcp://" .. ip .. ":" .. port)
-- end

function SMU2901A:info()
    self:setDetectString("\n")
    local ret = self:sendReceive("*IDN?\n", 2000)
    print("info", ret)
    if not ret or ret == '' then
        return false
    end
    return true
end

function SMU2901A:outputCurrent(set_curr, sens_vol) -- 恒流限压; sens：限定
    self:writeString(":FUNC:MODE CURR")
    local ret = self:writeString(":CURR " .. tostring(set_curr))
    self:writeString(":SENS:VOLT:RANG:AUTO 1")
    self:writeString(":SENS:VOLT:PROT " .. tostring(sens_vol))
    print("2901A_DEVICE outputCurrent,ret=", tostring(ret))
    time_utils.delay(100)
    self:writeString(":OUTP ON")
    return ret
end

function SMU2901A:outputVoltage(sequence) -- 恒压限流
    local set_volt = sequence.param1
    local sens_curr = sequence.param2
    self:writeString(":FUNC:MODE VOLT")
    local ret = self:writeString(":VOLT " .. tostring(set_volt))
    self:writeString(":SENS:CURR:RANG:AUTO 1")
    self:writeString(":SENS:CURR:PROT " .. tostring(sens_curr))
    print("2901A_DEVICE outputVoltage, ret=", tostring(ret))
    time_utils.delay(100)
    self:writeString(":OUTP ON")
    return ret
end

function SMU2901A:measureCurrent()
    local ret = self:sendReceive(":MEASure:CURRent?", 2000)
    print("2901A_DEVICE measureCurrent, ret=", tostring(ret))
    return ret
end

function SMU2901A:measureVoltage()
    local ret = self:sendReceive(":MEASure:VOLTage?", 2000)
    print("2901A_DEVICE measureVoltage, ret=", tostring(ret))
    return ret
end

function SMU2901A:openEx(ip, port)
    self:setDetectString("E")
    return self:open(tostring(ip) .. ":" .. tostring(port))
end

function SMU2901A:reset()
    self:writeString("*RST");
    self:writeString("*CLS");
    self:writeString(":SYST:COMM:ENAB ON,LAN");
end

function SMU2901A:enableOutput(mode) -- ON/OFF
    if tostring(mode) == "ON" then
        self:writeString(":OUTP ON")
    else
        self:writeString(":OUTP OFF")
    end
end

function SMU2901A:outputSource(set_val, sens_val, unit)
    if UnitUtil.isUnit(tostring(unit)) then
        if string.find(string.upper(unit), "A") then
            local set_val_2 = UnitUtil.convert_units(set_val, unit, "A")
            local sens_val_2 = UnitUtil.convert_units(sens_val, unit, "V")
            ret = self:outputCurrent(tonumber(set_val_2), tonumber(sens_val_2)) ---unit:A,V 
        else
            local set_val_2 = UnitUtil.convert_units(set_val, unit, "V")
            local sens_val_2 = UnitUtil.convert_units(sens_val, unit, "A")
            ret = self:outputVoltage(tonumber(set_val_2), tonumber(sens_val_2)) ---unit:V,A 
        end
    else
        error("ERR1001:Unknown Agilent Set unit")
    end
    return ret
end

function SMU2901A:measureValue(unit)
    local ret = nil
    if UnitUtil.isUnit(tostring(unit)) then
        if string.find(string.upper(unit), "A") then
            ret = self:measureCurrent()
            ret = UnitUtil.convert_units(ret, "A", unit)
        else
            ret = self:measureVoltage()
            ret = UnitUtil.convert_units(ret, "V", unit)
        end
    else
        error("ERR1001:Unknown Agilent Measure unit")
    end
    return ret
end

return SMU2901A
