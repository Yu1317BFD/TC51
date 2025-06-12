local UnitUtil = require("utils.UnitUtil")
local TcpClient = require("console.TcpClient")
local GenesysGENx = TcpClient:inherit()

function GenesysGENx:reset()
    self:writeString("*RST")
    self:writeString("*CLS")
    self:writeString("SYST:SET REM")
    self:writeString("OUTP:STAT 0")
    return true
end

function GenesysGENx:outputVoltage(voltage)
	local volt = voltage
    local cmd = ":VOLT "..volt.." :VOLT?"
	local ret = self:sendReceive(cmd, 3000)
	return ret
end

function GenesysGENx:outputCurrent(current)
	local curr = current
	local cmd = ":CURR "..curr.." :CURR?"
	local ret = self:sendReceive(cmd, 3000)
	return ret
end

function GenesysGENx:outputSet(status)
    local state = status
    local cmd = "OUTP:STAT "..state
    self:sendReceive(cmd, 3000)
    return true
end

function GenesysGENx:outputSource(value, unit)
    local ret = nil
    if UnitUtil.isUnit(unit) then
        if string.find(string.upper(unit), "A") then
            local valueEx = UnitUtil.convert_units(value, unit, "A")
            ret = self:outputCurrent(tonumber(valueEx))
        elseif string.find(string.upper(unit), "V") then
            local valueEx = UnitUtil.convert_units(value, unit, "V")
            ret = self:outputVoltage(tonumber(valueEx))
        else
            error("GenesysGENx:outputSource ->> Only output voltage and current, Pls confirm param")
        end
    else
        error("GenesysGENx:outputSource->>ERR1001:Unknown GENESYS output unit")
    end
    return ret;
end

function GenesysGENx:measureCurrent()
    local ret = self:sendReceive(":MEASure:CURRent?", 2000)
    print("Genesys measureCurrent, ret=", tostring(ret))
    return ret
end

function GenesysGENx:measureVoltage()
    local ret = self:sendReceive(":MEASure:VOLTage?", 2000)
    print("Genesys measureVoltage, ret=", tostring(ret))
    return ret
end

function GenesysGENx:measureValue(unit)
    local ret = nil
    if UnitUtil.isUnit(unit) then
        if string.find(string.upper(unit), "A") then
            local curr = self:measureCurrent()
            ret = UnitUtil.convert_units(curr, "A", unit)
        elseif string.find(string.upper(unit), "V") then
            local volt = self:measureVoltage()
            ret = UnitUtil.convert_units(volt, "V", unit)
        else
            error("GenesysGENx:measureValue ->> Only measure voltage and current, Pls confirm param")
        end
    else
        error("GenesysGENx:measureValue ->> ERR1001:Unknown Genesys Measure unit")
    end
    return ret
end

return GenesysGENx