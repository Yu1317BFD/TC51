print("instrument.MixEeprom: Load MixEeprom:lua!!!!!!....")
local MixEeprom = {}
local MIX = require("instrument.MIX")
local time_utils = require("utils.time_utils")
MixEeprom.deviceName = nil
MixEeprom.deviceList = {};
MixEeprom.nameList = {
    SibEEPROM = "sib_eeprom" -- Object name  = Device name
};

function MixEeprom:new(deviceName)
    if MixEeprom.deviceList[deviceName] then
        return MixEeprom.deviceList[deviceName];
    end

    local clone = {};
    for k, v in pairs(self) do
        clone[k] = v;
    end
    clone.deviceName = deviceName;

    MixEeprom.deviceList[deviceName] = clone;
    return clone;
end

-- {param1={0x23,{0xff, 0xff, 0xff}}}
function MixEeprom:writeEeprom(sequence)
    local args = sequence and sequence.param1;
    if not args then
        print("MixEeprom:writeEeprom: invalid param in param1")
        return false
    end

    table.insert(args, 1, self.deviceName)
    local address = args[2]
    local length = #args[3]
    local buffer = args[3]

    print("MixEeprom:writeEeprom", address, length, table.concat(buffer, ","))
    return MIX.sendRpcCmd("EEPROM_WRITE", args);
end

-- {param1={0x23,"1234"}
function MixEeprom:writeEepromString(sequence)
    local args = sequence and sequence.param1;
    if not args then
        print("MixEeprom:writeEepromString: invalid param in param1")
        return false
    end
    local wList = {};
    local length = #args[2];
    for i = 1, length do
        wList[i] = string.byte(args[2]:sub(i, i));
    end

    args[2] = wList;
    return self:writeEeprom(sequence);
end

-- {param1={0x23,5}
function MixEeprom:readEeprom(sequence)
    local args = sequence and sequence.param1;
    if not args then
        print("MixEeprom:readEeprom: invalid param in param1")
        return nil
    end

    table.insert(args, 1, self.deviceName)
    local ret = MIX.sendRpcCmd("EEPROM_READ", args);
    if ret == false then
        print("MixEeprom:readEeprom: read fail", args[2], args[3])
        return nil;
    end

    print("MixEeprom:readEeprom:", args[2], args[3], ret)
    local rList = {}
    for v in string.gmatch(tostring(ret), "[\r\n]+%s+(%d+)") do
        rList[#rList + 1] = tonumber(v);
    end
    return rList;
end

-- {param1={0x23,5}
function MixEeprom:readEepromString(sequence)
    local buffer = self:readEeprom(sequence)
    if buffer == nil then
        return buffer
    end

    local bufferStr = ""
    for i, v in ipairs(buffer) do
        bufferStr = bufferStr .. string.char(v);
    end
    return bufferStr;
end

print("instrument.MixEeprom: Load MixEeprom:lua successful!!!!!!....")
return MixEeprom
