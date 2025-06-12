local UnitUtil = require("utils.UnitUtil")
local SerialPort = require("console.SerialPort")
local EloadPLZ164WA = SerialPort:inherit()

local _timeout = 3000

function EloadPLZ164WA:setEload(value, level, unit)
    --- PLZ164WA default unit:A 
    if string.find(string.upper(unit), "A") then
        value = UnitUtil.convert_units(value, unit, "A")
    elseif string.find(string.upper(unit), "V") then
        value = UnitUtil.convert_units(value, unit, "V")
    else
        error("ERR1001:Unknown PLZ164WA Set unit")
    end

    if string.find(string.upper(unit), "V") then
        self:sendReceive("FUNC CV", _timeout)
        self:sendReceive("VOLT:RANG " .. level, _timeout)
        self:sendReceive("VOLT " .. value, _timeout)
    else
        self:sendReceive("FUNC CC", _timeout)
        self:sendReceive("CURR:RANG " .. level, _timeout)
        self:sendReceive("CURR " .. value, _timeout)
    end
    self:sendReceive("OUTP ON", _timeout)
    return true
end

function EloadPLZ164WA:measureEload(unit)
    local ret = nil
    if string.find(string.upper(unit), "V") then
        ret = self:sendReceive("MEAS:VOLT?", _timeout)
    else
        ret = self:sendReceive("MEAS:CURR?", _timeout)
    end
    return ret
end

function EloadPLZ164WA:turnOffEload(unit)
    if string.find(string.upper(unit), "V") then
        self:sendReceive("VOLT 0", _timeout)
    else
        self:sendReceive("CURR 0", _timeout)
    end
    self:sendReceive("OUTP OFF", _timeout)
    return true
end

return EloadPLZ164WA
