print("< Demo3 > Load instrument.Demo3.lua....")
local Demo3 = {}
local TMSync = require("TestContext.TMSync")
local time_utils = require("utils.time_utils")

Demo3.deviceList = {};
Demo3.deviceName = "dmmDevice";
Demo3.version = "0.0.0"
Demo3.detect = "\r\n";
Demo3.terminal = "\r\n";
Demo3.nameList = {
    DMM3058 = "DMM3058_deviceName" -- Object name  = Device name
};

function Demo3:inherit()
    local clone = {};
    for k, v in pairs(self) do
        clone[k] = v;
    end
    return clone;
end

function Demo3:new(deviceName)
    if Demo3.deviceList[deviceName] then
        return Demo3.deviceList[deviceName]
    end
    
    local clone = self:inherit()
    clone.deviceName = deviceName
    Demo3.deviceList[deviceName] = clone
    return clone
end

function Demo3:delete()
    if Demo3.deviceList[self.deviceName] then
        Demo3.deviceList[self.deviceName] = nil
    end
end

function Demo3:writeString(cmd)
    local isOK = TMSync.Send(self.deviceName..".".."writeString", {cmd}, 500)
    return isOK == "True"
end

function Demo3:sendReceive(cmd, timeout)
    local ret = TMSync.SendReceive(self.deviceName..".".."sendReceive", {cmd}, timeout)
    return ret:gsub(Demo3.detect, "")
end

function Demo3:open(addrOrCom)
    return self:sendReceive("open")
end

function Demo3:close()
    return self:sendReceive("close")
end

function Demo3:reset()
    return self:writeString("*RST") and self:sendReceive("*IDN?", 6000) and true or false
end

function Demo3:readID()
    local ID = self:sendReceive("*IDN?", 3000)
    ID = ID:gsub("\r", "")
    ID = ID:gsub("\n", "")
    return ID
end

function Demo3:configureDCVolt(sequence)
    local range = sequence.param1
    local resolution = sequence.param2
    local ret = self:writeString("CONFigure:VOLTage:DC " .. tostring(range) .. " " .. tostring(resolution), 3000)
    return ret
end

function Demo3:measureDCVolt()
    local volt = self:sendReceive(":MEASure:VOLTage:DC?", 3000)
    return tonumber(volt)
end

print("< Demo3 > Load instrument.Demo3.lua Success")

return Demo3

