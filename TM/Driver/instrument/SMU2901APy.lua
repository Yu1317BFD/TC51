local SMU2901APy = {}
local FNC = require("instrument.FNC")
local time_utils = require("utils.time_utils")
print("< instrument > Load instrument.SMU2901APy.lua....")
local visaSocket = require("instrument.visaClient"):new("visaSocket_deviceName")
-- local SMU2901APy = ZmqDevice:inherit()
-- SMU2901APy.type = "libTcp"
-- SMU2901APy.nameList = {
--     SMU2901APy = "SMU2901APy_deviceName"
-- }

function SMU2901APy.open(sequence)
    local deviceName = sequence.param1
    local resource = sequence.param2
    visaSocket:connectVisaDevice(deviceName, resource)
-- visaSocket:sendRecvFromPython("smu","IDN？")
    return true
end


function SMU2901APy.info()
    local SN = visaSocket:sendRecvFromPython("smu","*IDN?")
    print("SN", SN)
    return SN
end

function SMU2901APy.outputCurrent(set_curr, sens_vol) -- 恒流限压; sens：限定
    -- self:writeString(":FUNC:MODE CURR")
    visaSocket:sendToPython("smu",":FUNC:MODE CURR")
    -- local ret = self:writeString(":CURR " .. tostring(set_curr))
    visaSocket:sendToPython("smu",":CURR " .. tostring(set_curr))
    -- self:writeString(":SENS:VOLT:RANG:AUTO 1")
    visaSocket:sendToPython("smu",":SENS:CURR:RANG:AUTO 1")
    -- self:writeString(":SENS:VOLT:PROT " .. tostring(sens_vol))
    visaSocket:sendToPython("smu",":SENS:CURR:PROT "..tostring(sens_vol))
    -- print("2901A_DEVICE outputCurrent,ret=", tostring(ret))
    time_utils.delay(100)
    visaSocket:sendToPython("smu",":OUTP ON")
    return ret
end


function SMU2901APy.outputVoltage(sequence)
    local set_volt = tostring(sequence.param1)
    local sens_curr = tostring(sequence.param2)
    visaSocket:sendToPython("smu",":FUNC:MODE VOLT")
    visaSocket:sendToPython("smu",":VOLT "..set_volt)
    visaSocket:sendToPython("smu",":SENS:CURR:RANG:AUTO 1")
    visaSocket:sendToPython("smu",":SENS:CURR:PROT "..sens_curr)
    time_utils.delay(100)
    visaSocket:sendToPython("smu",":OUTP ON")
    return true
end

function SMU2901APy.measureCurrent(sequence)
    local ret = visaSocket:sendRecvFromPython("smu",":MEASure:CURRent?")
    print("2901A_DEVICE measureCurrent, ret=", tostring(ret))
    ret = tonumber(ret)
    ret = string.format("%.8f", ret);
    return ret
end



function SMU2901APy.measureCurrentAvg(sequence)
    local times = sequence.param1
    local period = sequence.param2
    local par = 1e6
    if sequence.unit then
        if sequence.unit == "A" then
            par = 1
        elseif sequence.unit == "mA" then
            par = 1e3 
        elseif sequence.unit == "uA" then
            par = 1e6
        else
            par = 1
        end
    end
    local intervalTime = period/times
    local sum = 0
    for i = 1,times do
        local current = SMU2901APy.measureCurrent()
        sum = sum + current
        time_utils.delay(intervalTime)
    end
    local avgVal = string.format("%.3f",(sum/times)*par)
    return avgVal
end




function SMU2901APy.measureVoltage(sequence)
    -- local ret = self:sendReceive(":MEASure:VOLTage?", 2000)
    local ret = visaSocket:sendRecvFromPython("smu",":MEASure:VOLTage?")
    print("2901A_DEVICE measureVoltage, ret=", tostring(ret))
    return ret
end



-- function SMU2901APy:outputVoltage(sequence) -- 恒压限流
--     local set_volt = sequence.param1
--     local sens_curr = sequence.param2
--     self:writeString(":FUNC:MODE VOLT")
--     local ret = self:writeString(":VOLT " .. tostring(set_volt))
--     self:writeString(":SENS:CURR:RANG:AUTO 1")
--     self:writeString(":SENS:CURR:PROT " .. tostring(sens_curr))
--     print("2901A_DEVICE outputVoltage, ret=", tostring(ret))
--     time_utils.delay(100)
--     self:writeString(":OUTP ON")
--     return ret
-- end



-- function SMU2901APy:openEx(ip, port)
--     self:setDetectString("E")
--     return self:open(tostring(ip) .. ":" .. tostring(port))
-- end

-- function SMU2901APy:reset()
--     self:writeString("*RST");
--     self:writeString("*CLS");
--     self:writeString(":SYST:COMM:ENAB ON,LAN");
-- end

function SMU2901APy.enableOutput(flag) -- ON/OFF
    local mode = tostring(flag)
    if tostring(mode) == "ON" then
        visaSocket:sendToPython("smu",":OUTP ON")
    else
        visaSocket:sendToPython("smu",":OUTP OFF")
    end
    return true
end

-- function SMU2901APy:outputSource(set_val, sens_val, unit)
--     if UnitUtil.isUnit(tostring(unit)) then
--         if string.find(string.upper(unit), "A") then
--             local set_val_2 = UnitUtil.convert_units(set_val, unit, "A")
--             local sens_val_2 = UnitUtil.convert_units(sens_val, unit, "V")
--             ret = self:outputCurrent(tonumber(set_val_2), tonumber(sens_val_2)) ---unit:A,V 
--         else
--             local set_val_2 = UnitUtil.convert_units(set_val, unit, "V")
--             local sens_val_2 = UnitUtil.convert_units(sens_val, unit, "A")
--             ret = self:outputVoltage(tonumber(set_val_2), tonumber(sens_val_2)) ---unit:V,A 
--         end
--     else
--         error("ERR1001:Unknown Agilent Set unit")
--     end
--     return ret
-- end

-- function SMU2901APy:measureValue(unit)
--     local ret = nil
--     if UnitUtil.isUnit(tostring(unit)) then
--         if string.find(string.upper(unit), "A") then
--             ret = self:measureCurrent()
--             ret = UnitUtil.convert_units(ret, "A", unit)
--         else
--             ret = self:measureVoltage()
--             ret = UnitUtil.convert_units(ret, "V", unit)
--         end
--     else
--         error("ERR1001:Unknown Agilent Measure unit")
--     end
--     return ret
-- end


print("< instrument > Load instrument.SMU2901APy.lua success")
return SMU2901APy
