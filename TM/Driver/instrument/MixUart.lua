local MixUart = {}
local MIX = require("instrument.MIX")
local common = require("utils.common")
local time_utils = require("utils.time_utils")

MixUart.isOpen = false;
MixUart.deviceName = nil
MixUart.terminal = "\r\n";
MixUart.deviceList = {};
MixUart.nameList = {
    UART = "uart" -- Object name  = Device name
    -- UART2 = "uart2",
    -- UART3 = "uart3",
    -- UART4 = "uart4",
};

function MixUart:new(deviceName)
    if MixUart.deviceList[deviceName] then
        return MixUart.deviceList[deviceName];
    end

    local clone = {};
    for k, v in pairs(MixUart) do
        clone[k] = v;
    end
    clone.deviceName = deviceName;

    MixUart.deviceList[deviceName] = clone;
    return clone;
end

function MixUart:delete()
    if MixUart.deviceList[self.deviceName] then
        MixUart.deviceList[self.deviceName] = nil
    end
end

function MixUart:openUart()
    local config_cmd = self.deviceName .. ".config"
    local open_cmd = self.deviceName .. ".open"
    local ret = MIX.sendRpcCmd(config_cmd)
    ret = MIX.sendRpcCmd(open_cmd)
    if (string.match(ret, "done")) then
        self.isOpen = true
        print("[MixUart:openUart] PCH open success!")
        return true
    else
        self.isOpen = false
        error("[MixUart:openUart] Please re-check the fixture. System stop!!")
        return false
    end
    print("[MixUart:openUart] Uart Port connect successfully")
end

function MixUart:getDeviceName(sequence)
    return self.deviceName;
end

function MixUart:closeUart()
    if self.isOpen then
        local cmd_close = self.deviceName .. ".close"
        MIX.sendRpcCmd(cmd_close, nil)
        self.isOpen = false
    end
    return true;
end

-- Description: send command to Emulation Board MCU
-- Param:   param1: MCU command, string
-- Return:  string
-- Eg:  writeString("EEPROM_WRITE(0x03@0x00@ABC)")
function MixUart:writeString(sequence) -- writeString
    local command = tostring(sequence.param1) .. self.terminal
    local ret = MIX.sendRpcCmd(self.deviceName .. ".write_string", {command})
    print("ret------>", ret)
    if (string.match(ret, "PASS")) or (string.match(ret, "done")) then
        return "--PASS--"
    else
        return tostring(ret)
    end
end

-- Description: read response from Emulation Board MCU with hex format, need to be translated to acsii format
-- Param:   -
-- Return:  string, after translate to acsii format from hex format
-- Eg:  readString()
function MixUart:readString(sequence) -- readString
    local ret = MIX.sendRpcCmd(self.deviceName .. ".read_string", {512})
    if (string.match(ret, "RPCError")) then
        return "--FAIL--" .. tostring(ret)
    end
    if (ret == nil) then
        print("[MixUart:readString] read string is nil!!!")
        return false
    end
    ret = string.gsub(ret, "\r", " ")
    ret = string.gsub(ret, "\n", " ")
    return ret
end

-- Description: send command to Emulation Board MCU
-- Param:   param1: MCU command, string
-- Return:  string
-- Eg:  WriteUart("EEPROM_WRITE(0x03@0x00@ABC)")
function MixUart:writeHex(sequence) -- WriteUart
    local command = tostring(sequence.param1)
    print("MixUart:writeHex send:", command)
    local numlist = {string.byte(command, 1, #command)}
    local ret = MIX.sendRpcCmd(self.deviceName .. ".write_hex", {numlist})
    if (string.match(ret, "done")) then
        return true
    else
        return tostring(ret)
    end
end

-- Description: read response from Emulation Board MCU with hex format, need to be translated to acsii format
-- Param:   -
-- Return:  string, after translate to acsii format from hex format
-- Eg:  readHex()
function MixUart:readHex(sequence) -- readHex
    local ret = MIX.sendRpcCmd(self.deviceName .. ".read_hex", {512})
    print("ret :", ret)
    if (string.match(ret, "RPCError")) then
        return "--FAIL--" .. tostring(ret)
    end

    if (ret == nil) then
        print("[MixUart:readHex] read string is nil!!!")
        return ""
    end

    ret = string.gsub(ret, "\r", "")
    ret = string.gsub(ret, "\n", "")
    ret = string.gsub(ret, " ", "")
    ret = string.sub(ret, 2, #ret - 1)
    local hex_list = common.split(ret, ",")
    local result = ""
    for k, v in pairs(hex_list) do
        print("v is ", v)
        result = result .. string.char(tonumber(v))
    end
    result = string.gsub(result, "\r", " ")
    result = string.gsub(result, "\n", " ")
    return result
end

function MixUart:waitDetect(sequence)
    local ret = MIX.sendRpcCmd(self.deviceName .. ".wait_detect")
    return string.match(tostring(ret), "PASS") ~= nil;
end

function MixUart:sendReceiveHex(sequence) -- WriteUart
    local command = tostring(sequence.param1)
    print("MixUart:sendReceiveHex send:", command)
    local numlist = {string.byte(command, 1, #command)}
    local ret = MIX.sendRpcCmd(self.deviceName .. ".send_receive_hex", {numlist})
    if (string.match(ret, "RPCError")) then
        return "--FAIL--" .. tostring(ret)
    end

    if (ret == nil) then
        print("[MixUart:sendReceiveHex] read string is nil!!!")
        return ""
    end

    ret = string.gsub(ret, "\r", "")
    ret = string.gsub(ret, "\n", "")
    ret = string.gsub(ret, " ", "")
    ret = string.sub(ret, 2, #ret - 1)
    local hex_list = common.split(ret, ",")
    local result = ""
    for k, v in pairs(hex_list) do
        print("v is ", v)
        result = result .. string.char(tonumber(v))
    end
    result = string.gsub(result, "\r", " ")
    result = string.gsub(result, "\n", " ")
    return result
end

function MixUart:sendReceiveString(sequence) -- readString
    local command = tostring(sequence.param1) .. self.terminal
    local timeout = (sequence and sequence.param1) or 3000
    local ret = MIX.sendRpcCmd(self.deviceName .. ".send_receive_string", {command, timeout})
    if (string.match(ret, "RPCError")) then
        return "--FAIL--" .. tostring(ret)
    end

    if (ret == nil) then
        print("[MixUart:sendReceiveString] read string is nil!!!")
        return false
    end
    ret = string.gsub(ret, "\r", " ")
    ret = string.gsub(ret, "\n", " ")
    return ret
end

return MixUart
