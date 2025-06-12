local CygEFS = {};
-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libCygEFS2Lua");
print("load libCygEFS2Lua.dylib")
local JsonUtil = require("utils.JsonUtil")
local common = require("utils.common")

CygEFS.deviceList = {};
CygEFS.boardName = "CygEFS";
CygEFS.client = nil;
CygEFS.calInfo = {}
CygEFS.cmdInfo = {}

function CygEFS:init(infoPath)
    local jsonInfo = JsonUtil.readJsonTable(infoPath);
    if jsonInfo == nil then
        assert(false, "calibrationInfo.json decode fail!");
    end

    self.cmdInfo = jsonInfo["CMD_CONFIG"];
    if self.cmdInfo == nil then
        error("CygEFS:init calibrationInfo.json doesn't contain 'CMD_CONFIG' key!");
    end

    if jsonInfo["CAL_INFO"] == nil then
        error("CygEFS:init calibrationInfo.json doesn't contain 'CAL_INFO' key!");
    end

    if jsonInfo["NET_INFO"] == nil then
        error("CygEFS:init calibrationInfo.json doesn't contain 'NET_INFO' key!");
    end

    local netTempBuffer = {}
    for boardName, boardInfo in pairs(jsonInfo["CAL_INFO"]) do
        if self.calInfo[boardName] then
            error("CygEFS:init: duplicative board name: ".. boardName);
        end

        local infoTable = {}
        local indexTempBuffer = {}
        for netName, calInfo in pairs(boardInfo) do
            -- print("netName",netName)
            if netTempBuffer[netName] then
                error("CygEFS:init: duplicative net name1: ".. netName);
            end

            local indexKey = tostring(calInfo.index)
            if indexTempBuffer[indexKey] then
                error("CygEFS:init: duplicative net index: ".. indexKey);
            end
            indexTempBuffer[indexKey] = ""
            netTempBuffer[netName] = ""
            infoTable[netName] = calInfo
            if jsonInfo["NET_INFO"] and jsonInfo["NET_INFO"][boardName] and jsonInfo["NET_INFO"][boardName][netName] then
                for _, newNetName in ipairs(jsonInfo["NET_INFO"][boardName][netName]) do
                    if netTempBuffer[newNetName] then
                        error("CygEFS:init: duplicative net name2: ".. newNetName);
                    end
                    netTempBuffer[newNetName] = ""
                    infoTable[newNetName] = calInfo
                end
            end
        end
        indexTempBuffer = nil
        self.calInfo[boardName] = infoTable;
    end

    netTempBuffer = nil
end

function CygEFS:getVersion()
    return libCygEFS2Lua.CygEFS2Lua.GetVersion()
end

function CygEFS:inherit()
    local clone = {};
    for k, v in pairs(self) do
        clone[k] = v;
    end
    return clone;
end

function CygEFS:new(boardName, type)
    if CygEFS.deviceList[boardName] then
        return CygEFS.deviceList[boardName];
    end

    local cmdInfo = self.cmdInfo[boardName]
    if cmdInfo == nil then
        assert(false, "calibrationInfo.json doesn't contain command config for board'" .. boardName .. "'!");
    end

    local calInfo = self.calInfo[boardName]
    if calInfo == nil then
        assert(false, "calibrationInfo.json doesn't contain netName for board'" .. boardName .. "'!");
    end

    local clone = self:inherit()

    clone.boardName = boardName;
    clone.client = libCygEFS2Lua.CygEFS2Lua(type or "");
    clone.client:SetCmdFormat(cmdInfo.FORMAT.writeByteCmd, cmdInfo.FORMAT.readByteCmd, cmdInfo.FORMAT.OKAck);
    clone.client:SetCmdOption(cmdInfo.OPTION.spliter, cmdInfo.OPTION.prefix, cmdInfo.OPTION.readByteAck)
    CygEFS.deviceList[boardName] = clone;

    return clone;
end

function CygEFS:delete()
    if self.client then
        self.client:Close();
        -- self.client:delete();
        self.client = nil;
    end

    if CygEFS.deviceList[self.boardName] then
      CygEFS.deviceList[self.boardName] = nil
    end
end

function CygEFS:deleteAll()
    for k, v in pairs(CygEFS.deviceList) do
        v:delete()
    end
end

--------------Create own device connection by below function--------------
function CygEFS:isOpen()
    return self.client:IsOpen();
end

function CygEFS:open(addrOrCom) -- Type:string example:"127.0.0.1:7601"(tcp) "COM3"(winsow serial) "/dev/cu.usbserial-AQ00Q62C"(mac serial)
    return self.client:Open(addrOrCom);
end

function CygEFS:close()
    self.client:Close()
end

function CygEFS:setDetectString(Regex) -- Type:string example:"\r\n"
    return self.client:SetDetectString(Regex)
end

function CygEFS:setSerialSetting(settings) -- Type:string example:"115200,n,8,1"
    return self.client:SetSerialSetting(settings)
end

function CygEFS:setTimeout(timeout) -- Type:uint Unit:ms example:500
    return self.client:SetTimeout(timeout)
end

-- writeByteCmd:"[]eeprom write(pdd,cat08,%02x,%d,%s)\r\n" readByteCmd:"[]eeprom read(pdd,cat08,%02x,%d)\r\n" 
-- writeByteCmd:"i2c write:reg16 0xA1 0x%04X %d byte %s\r\n" readByteCmd:"i2c read:reg16 0xA0 0x%04X %d byte\r\n" 
-- writeByteCmd:"sib_board.eeprom_write#[\"sib_board\",%02x,%d,%s]" readByteCmd:"sib_board.eeprom_read#[\"sib_board\",%02x,%d]" 
-- function CygEFS:setCmdFormat(writeByteCmd, readByteCmd, OKAck)
--     return self.client:SetCmdFormat(writeByteCmd, readByteCmd, OKAck);
-- end
--------------Create own device connection by above function--------------

--------------Using device connection callback by below function--------------
function CygEFS:setI2cLuaCallBack(wFuncPt, rFuncPt)
    return self.client:SetI2cLuaCallBack(wFuncPt, rFuncPt, self)
end
--------------Using device connection callback by above function-------------- 

-- spliter:","  prefix:"0x"   
-- readByteAck:"\\[\\]ACK\\((.+);DONE;.+\r\n"
-- readByteAck:".+\r\n(.+)\r\n.+\r\n"
-- readByteAck:"\\[(.+)\\]"
-- function CygEFS:setCmdOption(spliter, prefix, readByteAck)
--     return self.client:SetCmdOption(spliter, prefix, readByteAck)
-- end

function CygEFS:readEeprom(address, length)
    local cmdInfo = self.cmdInfo[self.boardName]
    local retStr = self.client:ReadEeprom(address, length)
    local retBuffer = common.split(tostring(retStr), cmdInfo.OPTION.spliter);
    local buffer = {};
    for i, v in ipairs(retBuffer) do
        buffer[#buffer + 1] = tonumber(v, 16)
    end
    return buffer
end

function CygEFS:readEepromString(address, length)
    local cmdInfo = self.cmdInfo[self.boardName]
    local retStr = self.client:ReadEeprom(address, length)
    local retBuffer = common.split(tostring(retStr), cmdInfo.OPTION.spliter);
    local bufferStr = "";
    for i, v in ipairs(retBuffer) do
        bufferStr = bufferStr .. string.char(tonumber(v, 16));
    end
    return bufferStr
end

function CygEFS:writeEeprom(address, buffer)
    local cmdInfo = self.cmdInfo[self.boardName]
    local length = #buffer;
    local wList = {};
    for i, v in ipairs(buffer) do
        wList[#wList + 1] = string.format("%s%02x", cmdInfo.OPTION.prefix, v);
    end
    return self.client:WriteEeprom(address, length, table.concat(wList, cmdInfo.OPTION.spliter))
end

function CygEFS:writeEepromString(address, buffer)
    local cmdInfo = self.cmdInfo[self.boardName]
    local length = #buffer;
    local wList = {};
    for i = 1, length do
        wList[#wList + 1] = string.format("%s%02x", cmdInfo.OPTION.prefix, string.byte(buffer:sub(i, i)))
    end

    return self.client:WriteEeprom(address, length, table.concat(wList, cmdInfo.OPTION.spliter))
end

function CygEFS:readLayoutVersion()
    return self.client:ReadLayoutVersion();
end

function CygEFS:writeLayoutVersion(version) -- Type:Byte example: 0x02
    return self.client:WriteLayoutVersion(version);
end

function CygEFS:readStorageSize()
    return self.client:ReadStorageSize();
end

function CygEFS:writeStorageSize(size) -- Type:number example:32
    return self.client:WriteStorageSize(size);
end

function CygEFS:readPCBASN()
    return self.client:ReadPCBASN();
end

function CygEFS:writePCBASN(sn) -- Type:string example:"CYG118_MLB_MAIN_WIB_B03"
    return self.client:WritePCBASN(sn);
end

function CygEFS:readERSVersion()
    return self.client:ReadERSVersion();
end

function CygEFS:writeERSVersion(version) -- Type:byte example:0x01
    return self.client:WriteERSVersion(version);
end

function CygEFS:readHWConfig()
    return self.client:ReadHWConfig();
end

function CygEFS:writeHWConfig(config) -- Type:number example:123
    return self.client:WriteHWConfig(config);
end

function CygEFS:readCalNo()
    return self.client:ReadCalNo();
end

function CygEFS:writeCalNo(number) -- Type:byte example:0x00
    return self.client:WriteCalNo(number);
end

function CygEFS:readReserved()
    return self.client:ReadReserved();
end

function CygEFS:writeReserved(strcontent) -- Type:string example:"ABC"
    return self.client:WriteReserved(strcontent);
end

function CygEFS:writeSMTChecksum()
    return self.client:WriteSMTChecksum();
end

function CygEFS:checkSMTChecksum() -- return true/false
    return self.client:CheckSMTChecksum();
end

function CygEFS:readCalDate(netName) -- Type:number example:0~165
    local calInfo = self.calInfo[self.boardName]
    return self.client:ReadCalDate(calInfo[netName].index);
end

function CygEFS:readCalData(netName) -- Type:number example:0~165
    local calInfo = self.calInfo[self.boardName]
    local calData = nil
    if calInfo[netName] and calInfo[netName].address then
        calData = self:readEepromString(calInfo[netName].address, calInfo[netName].length)
    else
        calData = self.client:ReadCalData(calInfo[netName].index);
    end

    calData = string.gsub(tostring(calData), "%-%-", "-");
    local gain, offset = string.match(calData, "([%+%-][%d%.]+)([%+%-][%d%.]+)");
    if gain == nil or offset == nil then
        gain = string.sub(calData, 1, 8);
        offset = string.sub(calData, 9, 16);
    end

    gain = tonumber(gain)
    offset = tonumber(offset)

    if gain == nil then
        error("read gain data fail for netName:" .. netName .. " raw data:" .. calData)
    end

    if offset == nil then
        error("read offset data fail for netName:" .. netName .. " raw data:" .. calData)
    end

    return gain, offset;
end

function CygEFS:getCalInfo(netName)
    return self.calInfo[self.boardName] and self.calInfo[self.boardName][netName]
end

function CygEFS:readAllCalData()
    -- body
    local calInfo = self.calInfo[self.boardName]
    for netName, netInfo in pairs(calInfo) do
        calInfo[netName].gain, calInfo[netName].offset = self:readCalData(netName)
    end
end

function CygEFS:writeCalData(netName, gain, offset) -- Type:number example:1~87
    local calInfo = self.calInfo[self.boardName]
    if calInfo[netName].address then
        local gainStr = string.format("%s%.5f", gain >= 0 and "+" or "", gain)
        local offsetStr = string.format("%s%.5f", offset >= 0 and "+" or "", offset)
        local bufferStr = gainStr:sub(1, 8) .. offsetStr:sub(1, 8)
        return self:writeEepromString(calInfo[netName].address, bufferStr)
    else
        return self.client:WriteCalData(calInfo[netName].index, gain, offset)
    end
end

function CygEFS:checkCalDataChecksum(netName) -- Type:number example:0~165 return true/false
    local calInfo = self.calInfo[self.boardName]
    return self.client:CheckCalDataChecksum(calInfo[netName].index);
end

function CygEFS:readCompanyName()
    return self.client:ReadCompanyName();
end

function CygEFS:writeCompanyName(name) -- Type:string example:"CYG_BU1"
    return self.client:WriteCompanyName(name);
end

function CygEFS:readPCBAName()
    return self.client:ReadPCBAName();
end

function CygEFS:writePCBAName(name) -- Type:string example:"CYG678D_TIB_A02"
    return self.client:WritePCBAName(name);
end

function CygEFS:readSMTVendor()
    return self.client:ReadSMTVendor();
end

function CygEFS:writeSMTVendor(name) -- Type:string example:"ChengTai"
    return self.client:WriteSMTVendor(name);
end

function CygEFS:readSMTDate()
    return self.client:ReadSMTDate();
end

function CygEFS:writeSMTDate(date) -- Type:string example:"20200909"
    return self.client:WriteSMTDate(date);
end

function CygEFS:readShippingDate()
    return self.client:ReadShippingDate();
end

function CygEFS:writeShippingDate(date) -- Type:string example:"20200909"
    return self.client:WriteShippingDate(date);
end

function CygEFS:readTestSWVersion()
    return self.client:ReadTestSWVersion();
end

function CygEFS:writeTestSWVersion(version) -- Type:string example:"V1.00.000/NA"
    return self.client:WriteTestSWVersion(version);
end

function CygEFS:readTestDate()
    return self.client:ReadTestDate();
end

function CygEFS:writeTestDate(date)
    return self.client:WriteTestDate(date);
end

function CygEFS:readTestResult()
    return self.client:ReadTestResult();
end

function CygEFS:writeTestResult(result)
    return self.client:WriteTestResult(result);
end

function CygEFS:readFixtureID()
    return self.client:ReadFixtureID();
end

function CygEFS:writeFixtureID(ID) -- Type:string example:"0001" 0001-9999
    return self.client:WriteFixtureID(ID);
end

function CygEFS:writeFixtureName(name)
    return self.client:WriteFixtureName(name);
end

function CygEFS:readFixtureName()
    return self.client:ReadFixtureName();
end

function CygEFS:readChannelID()
    return self.client:ReadChannelID();
end

function CygEFS:writeChannelID(ID) -- Type:string example:"CH00" CH00-CH99
    return self.client:WriteChannelID(ID);
end

function CygEFS:writeCDAChecksum() -- return true/false
    return self.client:WriteCDAChecksum();
end

function CygEFS:checkCDAChecksum() -- return true/false
    return self.client:CheckCDAChecksum();
end

return CygEFS
