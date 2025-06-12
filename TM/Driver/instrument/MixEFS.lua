print("< instrument.MixEFS > Load MixEFS.lua!!!!!!....")
local CygEFS = require("console.CygEFS")
local MixEFS = CygEFS:inherit()
local MIX = require("instrument.MIX")
local json = require("dkjson");
local common = require("utils.common")
local fNew = MixEFS.new
MixEFS.nameList = {
    SibBoard = "SIB_BOARD" -- Object name  = board name
}

local function writeEFSBase(address, size, data, obj)
    local wList = {};
    local cmdInfo = obj.cmdInfo[obj.boardName]
    local dataBuffer = common.split(tostring(data), cmdInfo.OPTION.spliter);
    for i, v in ipairs(dataBuffer) do
        if i <= size then
            wList[i] = tonumber(v, 16);
        else
            break
        end
    end

    local method, argsFormat = cmdInfo.FORMAT.writeByteCmd:match("([^#]+)#(.+)");

    local server, service, commands = string.match(method, "(.+)%.(.+)%.(.+)")
    if server ~= nil then
        method = service .. "." .. commands
    end

    local args = json.decode(string.format(argsFormat, address, table.concat(wList, cmdInfo.OPTION.spliter)))
    return MIX.sendRpcCmd(method, args) == cmdInfo.FORMAT.OKAck;
end

local function readEFSBase(address, size, obj)
    local cmdInfo = obj.cmdInfo[obj.boardName]
    local method, argsFormat = cmdInfo.FORMAT.readByteCmd:match("([^#]+)#(.+)");

    local server, service, commands = string.match(method, "(.+)%.(.+)%.(.+)")
    if server ~= nil then
        method = service .. "." .. commands
    end

    local args = json.decode(string.format(argsFormat, address, size))
    local ret = MIX.sendRpcCmd(method, args);
    if ret == false then
        return "";
    end

    local rList = {}
    for k,v in pairs(ret) do
        rList[#rList + 1] = string.format("%s%02x", cmdInfo.OPTION.prefix, tonumber(v));
    end
    return table.concat(rList, cmdInfo.OPTION.spliter);
end

local function writeI2cEFS(address, size, data, obj)
    local status, ret = pcall(writeEFSBase, address, size, data, obj)
    return ((status == true) and ret) or false;
end

local function readI2cEFS(address, size, obj)
    local status, ret = pcall(readEFSBase, address, size, obj)
    return ((status == true) and ret) or "";
end

function MixEFS:new(boardName, type)
    local obj = fNew(self, boardName, type)
    obj:setI2cLuaCallBack(writeI2cEFS, readI2cEFS)
    return obj
end

function MixEFS:debug(sequence)
    -- Mix
    local ret = self:readEeprom(0x00, 3);
    print("MixEeprom:debug entry")
    print("self:writeEeprom(0x00,3,\"0x12,0x23,0x34\")", sibEFS:writeEeprom(0x00, 3, "0x12,0x23,0x34"));
    print("self:readEeprom(0x00,3)", ret);
    -- ret = nil;
    -- MixEeprom:writeEepromString({param1={"sib_test_kadabra_mandos_eeprom",0,"2134"}});
    print("MixEeprom:debug done")

    -- collectgarbage()
    -- MixEeprom:writeEepromString({param1={"sib_test_kadabra_mandos_eeprom",0,"21345678234567892345678923456789"}});
end

local calJson = CurrentDir() .. "\\Driver\\config\\calibrationInfo.json";
MixEFS:init(calJson)
    
print("< instrument.MixEFS > Load MixEFS.lua successful !!!...")
return MixEFS