print("< PowerDP932A > Load instrument.PowerDP932A.lua....")
local ZmqDevice = require("console.ZmqDevice")
local PowerDP932A = ZmqDevice:inherit()
local func_open = PowerDP932A.open
local func_close = PowerDP932A.close
local func_sendReceive = PowerDP932A.sendReceive
local func_writeString = PowerDP932A.writeString
local sequence_utils = require("utils.sequence_utils")
local time_utils = require("utils.time_utils")
local chanelStr = "CH" .. tostring(args.id + 1)
local BLEObj = require("instrument.RF52832"):new("RF52832_deviceName")
local DUT = require("instrument.DUT")
PowerDP932A.locker = nil
PowerDP932A.type = "libTcp"
PowerDP932A.nameList = {
    DCPower = "DP932A_deviceName" -- Object name  = Device name
};

function PowerDP932A:open(addrOrCom)
    self:setDetectString("\n")
    self:setTerminalString("\r\n")
    self.locker = InstrumentLocker()
    self.locker:createInstrumentLocker(self.deviceName)
    if func_open(self, addrOrCom) then
        return self:reset() and self:setOVPVaule({param1="5.3"}) and self:setOCPVaule({param1="0.35"}) and true or false
    end
    return false
end

function PowerDP932A:close()
    self.locker:deleteInstrumentLocker()
    return func_close(self)
end

function PowerDP932A:writeString(cmd)
    self.locker:lockInstrument()
    local isOK = func_writeString(self, cmd)
    self.locker:unlockInstrument()
    return isOK
end

function PowerDP932A:sendReceive(cmd, timeout)
    self.locker:lockInstrument()
    local ret = func_sendReceive(self, cmd, timeout)
    self.locker:unlockInstrument()
    return ret
end

function PowerDP932A:readID()
    local ID = self:sendReceive("*IDN?", 3000)
    ID = ID:gsub("\r", "")
    ID = ID:gsub("\n", "")
    return ID
end

function PowerDP932A:reset()
    -- self:setOuputStatus({param1="OFF"})
    -- self:writeString("*RST")
    self:writeString("*CLS")
    return true
end

local function parseResult(result, fromUnit, toUnit)
    if result then
        local ret = string.match(result, "(%d+%.*%d*)[\r\n]*")
        if ret and toUnit then
            return sequence_utils.convert_units(ret, fromUnit, toUnit)
        end
        return ret
    end
    return false
end

function PowerDP932A:measureVoltage(sequence)
    local powerUnit = "A"
    local cmd = ":MEAS? " .. chanelStr
    local ret = self:sendReceive(cmd, 3000)
    return parseResult(ret, powerUnit, sequence.unit)
end

function PowerDP932A:measureCurrent(sequence)
    local powerUnit = "V"
    local cmd = ":MEAS:CURR? " .. chanelStr
    local ret = ""
    for i=1,3 do
        ret = self:sendReceive(cmd, 2000)
        if ret == "" then
            time_utils.delay(500)
        else
            break
        end
    end
    return parseResult(ret, powerUnit, sequence.unit)
end

function PowerDP932A:measureCurrentEx(sequence)
    local curr = self:measureCurrent(sequence)
    if tonumber(curr) < tonumber(sequence.param1) then
        curr = self:measureCurrent(sequence)
    end
    return curr
end

function PowerDP932A:measurePower(sequence)
    local powerUnit = "W"
    local cmd = ":MEAS:POWE? " .. chanelStr
    local ret = self:sendReceive(cmd, 3000)
    return parseResult(ret, powerUnit, sequence.unit)
end

function PowerDP932A:setOCPVaule(sequence)
    local vaule = sequence.param1
    local cmd = ":OUTP:OCP:VAL " .. chanelStr .. "," .. vaule
    local ret = self:writeString(cmd, 3000)
    time_utils.delay(100)
    cmd = ":OUTP:OCP " .. chanelStr .. ",ON"
    ret = self:writeString(cmd, 3000)
    return ret
end

function PowerDP932A:setOVPVaule(sequence)
    local vaule = sequence.param1
    local cmd = ":OUTP:OVP:VAL " .. chanelStr .. "," .. vaule
    local ret = self:writeString(cmd, 3000)
    time_utils.delay(100)
    cmd = ":OUTP:OVP " .. chanelStr .. ",ON"
    ret = self:writeString(cmd, 3000)
    return ret
end

function PowerDP932A:closeOCP()
    local cmd = ":OUTP:OCP " .. chanelStr .. ",OFF"
    local ret = self:writeString(cmd, 3000)
    return ret
end

function PowerDP932A:closeOVP()
    local cmd = ":OUTP:OVP " .. chanelStr .. ",OFF"
    local ret = self:writeString(cmd, 3000)
    return ret
end

function PowerDP932A:setCurrent(sequence)
    local vaule = sequence.param1
    local cmd = ":SOURce" .. tostring(args.id + 1) .. ":CURRent " .. vaule
    local ret = self:writeString(cmd, 3000)
    return ret
end

function PowerDP932A:setVoltage(sequence)
    local vaule = sequence.param1
    local cmd = ":SOURce" .. tostring(args.id + 1) .. ":VOLTage " .. vaule
    local ret 
    local retryTimes = 3
    for i=1,retryTimes do
        ret = self:writeString(cmd, 3000)
        if ret and ret ~= "" then
            break
        end
    end
    return ret
end

function PowerDP932A:setOuputStatus(sequence)
    local status = sequence.param1
    local ret = ""
    local exceptRet = "0"
    local cmd = ":OUTP " .. chanelStr .. "," .. status
    local ip = CONFIG.INS_ADDR[PowerDP932A.nameList["DCPower"]]
    if status == "ON" then
        exceptRet = "1"
    end
    for i=1,3 do
        if i == 3 then
            self:close()
            time_utils.delay(500)
            self:open(ip)
            time_utils.delay(500)
        end
        self:writeString(cmd, 3000)
        time_utils.delay(500)
        ret = self:sendReceive(":OUTP? "..chanelStr, 3000)
        ret = ret:gsub("%s","")
        if ret == exceptRet then
            break
        end
        if exceptRet == "1" then
            self:writeString(":OUTP " .. chanelStr .. ",OFF" , 3000)
            time_utils.delay(500)
        end
    end
    return ret == exceptRet
end

function PowerDP932A:setBattery(sequence)
    local status  = tonumber(sequence.param1)
    local battery = tonumber(sequence.param2)
    if status < (battery-5) or status > (battery+5) then
        BLEObj:entryATCmdMode()
        -- BLEObj:scanDevicesWithTimeout({timeout="10"})
        if status < (battery-5) then
            print("<<<<<<<<<<<<<<<<<<<<<xiao")
            self:setOuputStatus({param1="on"})
            while status < (battery-5) do 
                status = BLEObj:getCharge()
                time_utils.delay(10000)
                -- "###############2 status"
            end
            self:setOuputStatus({param1="off"})
        elseif status > (battery+5) then
            print("<<<<<<<<<<<<<<<<<<<<<da")
            BLEObj:exitATCmdMode()
            self:setOuputStatus({param1="off"})
            DUT.sendCmd2BLE_M3({param1="unlock"})
            DUT.sendCmd2BLE_M3({param1="treatment_on_default",param2="100"})
            BLEObj:entryATCmdMode()
            while status > (battery+5) do 
                status = BLEObj:getCharge()
                time_utils.delay(10000)
            end
            BLEObj:exitATCmdMode()
            DUT.sendCmd2BLE_M3({param1="treatment_off_default",param2="100"})
        end
        BLEObj:exitATCmdMode()
    end
    return status
end

print("< PowerDP932A > Load instrument.PowerDP932A.lua Success")

return PowerDP932A
