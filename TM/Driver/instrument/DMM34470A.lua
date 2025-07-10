local UnitUtil = require("utils.UnitUtil")
local time_utils = require("utils.time_utils")
local ZmqDevice = require("console.ZmqDevice")

local DMM34470A = ZmqDevice:inherit()
DMM34470A.type = "libTcp"
DMM34470A.nameList = {
    DMM34470A = "DMM34470A_deviceName"
}

function DMM34470A:reset()
    self:writeString("*RST")
    self:writeString("*CLS")
    self:writeString("SYSTEM:REMOTE")
end


function DMM34470A:IDN()
    self:setDetectString("\n")
    self:setTerminalString("\n")
    local device_SN = self:sendReceive("*IDN?", 3000)
    return device_SN
end

function DMM34470A:measureRes(mode,range)
    local agilent, par = 1,0
    -- self:setDetectString("E")
    self:writeString("CONF:RES "..range)
    if mode == "2line" then
        self:writeString("RES:OCOM OFF")
    else 
        self:writeString("RES:OCOM ON")
    end
    local ret = self:sendReceive("READ?", 3000)
    -- self:writeString("MEAS:VOLT:DC?")
    ret, par = string.match(tostring(ret), "([+-]?%d.-)E([+-]?%d*)[\r\n]");
    assert(ret ~= nil, "Read 34401 Error (Volt Data Format Error):\r\n" .. tostring(ret));
    ret = tonumber(ret) * 10 ^ par;
    ret = string.format("%.6f", ret * agilent);
    return ret;
end


function DMM34470A:measureFreq()
    local agilent, par = 1,0
    local ret = self:sendReceive("MEASure:FREQuency?", 3000) --unit Hz
    ret, par = string.match(tostring(ret), "([+-]?%d.-)E([+-]?%d*)[\r\n]");
    assert(ret ~= nil, "Read 34401 Error (Volt Data Format Error):\r\n" .. tostring(ret));
    ret = tonumber(ret) * 10 ^ par;
    ret = string.format("%.3f", ret * agilent);
    return ret
end


function DMM34470A:measureValue(cmdmode, unit, mode)
    local agilent, par, cmd, unitEx = 1, 0, nil, nil
    if string.upper(tostring(cmdmode)) == "CAUTO" then
        cmd = "MEAS:CURR:DC?"
        unitEx = "A"
    elseif string.upper(tostring(cmdmode)) == "C10A" then
        cmd = "MEAS:CURR:DC? 10A"
        unitEx = "A"
    elseif string.upper(tostring(cmdmode)) == "C3A" then
        cmd = "MEAS:CURR:DC? 3A"
        unitEx = "A"
    elseif string.upper(tostring(cmdmode)) == "C1A" then
        cmd = "MEAS:CURR:DC? 1A"
        unitEx = "A"
    elseif string.upper(tostring(cmdmode)) == "C1MA" then
        cmd = "MEAS:CURR:DC? 1mA"
        unitEx = "A"
    elseif string.upper(tostring(cmdmode)) == "VAUTO" then
        cmd = "MEAS:VOLT:DC?"
        unitEx = "V"
    elseif string.upper(tostring(cmdmode)) == "V10V" then
        cmd = "MEAS:VOLT:DC? 10, 0.000001"
        unitEx = "V"
    else
        print(string.upper(tostring(cmdmode)))
        error("34470A->>AgilentMeas:Unknown cmd")
    end

    if UnitUtil.isUnit(tostring(unit)) then
        agilent = UnitUtil.convert_units(agilent, unitEx, unit)
    else
        error("34470A->>AgilentMeas:Unknown unit")
    end
    print("DMM34470A measureValue send cmd: " .. tostring(cmd))
    -- if mode and string.find(string.upper(unit), "V") then
    --     cmd = string.gsub(cmd, "DC", "AC")
    -- end
    self:setDetectString("E")
    local ret = self:sendReceive(cmd, 3000)
    ret, par = string.match(tostring(ret), "([+-]?%d.-)E([+-]?%d*)[\r\n]");
    assert(ret ~= nil, "Read 34401 Error (Volt Data Format Error):\r\n" .. tostring(ret));
    ret = tonumber(ret) * 10 ^ par;
    ret = string.format("%.6f", ret * agilent);
    return ret;
end

function DMM34470A:colloectAC(count, outpath)
    self:setDetectString("\n")
    self:writeString("SAMP:COUN " .. tostring(count) .. "\n")
    local ret = self:sendReceive("READ?", 300000)
    if ret then
        ret = string.gsub(ret, " ", "")
        ret = string.gsub(ret, "\n", "")
        ret = string.gsub(ret, ",", "\n")
    end
    local fp = io.open(outpath, "w")
    print("outpath:" .. outpath)
    if fp then
        fp:write("DMM\n" .. ret)
        fp:flush()
        fp:close()
    else
        print("dmm out file nil")
    end
    return "done"
end

function DMM34470A:setDCRange(range)
    local cmd = "VOLT:DC:RANGE " .. tostring(range) .. "\n"
    self:writeString(cmd)
    print("setDCRange:" .. cmd)
end

function DMM34470A:adjustRangeToMeas( point,unit )
    local measRange,measValue = 3,nil
    local ret = nil
    if string.find(string.upper(tostring(unit)),"A") then
        local _unit = string.lower(unit)
        local _point = math.abs(point)
        local unitTab = {a = 1, ma = 1E-3, ua = 1E-6, v = 1, mv = 1E-3, uv = 1E-6}
        _point = _point * unitTab[_unit]
        measRange = _point + 0.005 + _point * 0.2
        if measRange > 3 then
            measRange = 3 
        end
        self:setDCRange(measRange)
        ret = self:measureValue("CAUTO",unit)
    else
        measRange = (math.abs(point)+200)/1000.0
        self:setDCRange(measRange)
        ret = self:measureValue("VAUTO",unit)
    end
    print("DMM34470A:adjustRangeToMeas ret ---> "..ret)
    return ret
end




return DMM34470A
