local UnitUtil = require("utils.UnitUtil")
local time_utils = require("utils.time_utils")
local TcpClient = require("console.TcpClient")
local SMU2902B = TcpClient:inherit()

function SMU2902B:outputCurrent(set_curr, sens_vol) -- 恒流限压; sens：限定
    self:writeString(":FUNC:MODE CURR")
    local ret = self:writeString(":CURR " .. tostring(set_curr))
    self:writeString(":SENS:VOLT:RANG:AUTO 1")
    self:writeString(":SENS:VOLT:PROT " .. tostring(sens_vol))
    print("2902B_DEVICE outputCurrent,ret=", tostring(ret))
    time_utils.delay(100)
    self:writeString(":OUTP ON")
    return ret
end

function SMU2902B:outputVoltage(set_volt, sens_curr) -- 恒压限流
    self:writeString(":FUNC:MODE VOLT")
    local ret = self:writeString(":VOLT " .. tostring(set_volt))
    self:writeString(":SENS:CURR:RANG:AUTO 1")
    self:writeString(":SENS:CURR:PROT " .. tostring(sens_curr))
    print("2902B_DEVICE outputVoltage, ret=", tostring(ret))
    time_utils.delay(100)
    self:writeString(":OUTP ON")
    return ret
end

function SMU2902B:measureCurrent()
    local ret = self:sendReceive(":MEASure:CURRent?", 2000)
    print("2902B_DEVICE measureCurrent, ret=", tostring(ret))
    return ret
end

function SMU2902B:measureVoltage()
    local ret = self:sendReceive(":MEASure:VOLTage?", 2000)
    print("2902B_DEVICE measureVoltage, ret=", tostring(ret))
    return ret
end

function SMU2902B:openEx(ip, port)
    self:setDetectString("E")
    return self:open(tostring(ip) .. ":" .. tostring(port))
end

function SMU2902B:reset()
    self:writeString("*RST");
    self:writeString("*CLS");
    self:writeString(":SYST:COMM:ENAB ON,LAN");
end

function SMU2902B:enableOutput(mode) -- ON/OFF
    if tostring(mode) == "ON" then
        self:writeString(":OUTP ON")
    else
        self:writeString(":OUTP OFF")
    end
end

function SMU2902B:outputSource(set_val, sens_val, unit)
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

function SMU2902B:measureValue(unit)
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

return SMU2902B
