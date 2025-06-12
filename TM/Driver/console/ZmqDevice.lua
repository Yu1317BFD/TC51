local ZmqDevice = {};
-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"

require("libTcp");
require("libSerial");
require("libZmqClient");
require("libTcpServer");
require("libZmqServer2Lua");
require("libTcpClient2Lua");

ZmqDevice.deviceList = {};
ZmqDevice.deviceName = "BaseDevice";
ZmqDevice.terminal = "\r\n";
ZmqDevice.version = "0.0.0"
ZmqDevice.obj = nil;
ZmqDevice.type = nil;

-- function ZmqDevice:inherit()
--     local clone = {};
--     for k, v in pairs(self) do
--         clone[k] = v;
--     end
--     return clone;
-- end

function ZmqDevice:inherit()
    local clone = {}
    setmetatable(clone, self)
    self.__index = self
    return clone
end

function ZmqDevice:new(myDeviceName, myDeviceType, serverClient)
    if ZmqDevice.deviceList[myDeviceName] then
        return ZmqDevice.deviceList[myDeviceName];
    end

    local clone = self:inherit()
    clone.deviceName = myDeviceName;
    if myDeviceType ~= nil then
        clone.type = myDeviceType
    end
    if serverClient then
        clone.obj = serverClient;
    else
        if clone.type == 'tcp' then
            clone.obj = libTcpClient2Lua.TcpClient2Lua();
        elseif clone.type == "libTcp" then
            clone.obj = TcpClient:new();
        elseif clone.type == 'serial' then
            clone.obj = Serial:new();
        elseif clone.type == 'zmqclient' then
            clone.obj = CZmqClient:new();
        elseif clone.type == 'zmqserver' then
            clone.obj = libZmqServer2Lua.ZmqServer2Lua();
        else
            error("unknow device type in param: '" .. tostring(myDeviceType) .. "'")
            -- clone.obj = Serial:new();
        end
    end

    ZmqDevice.deviceList[myDeviceName] = clone;
    return clone;
end

function ZmqDevice:delete()
    if self.obj then
        self.obj:Close();
        -- self.obj:delete();
        self.obj = nil;
    end
end

function ZmqDevice:deleteAll()
    for k, v in pairs(ZmqDevice.deviceList) do
        v:Close();
    end
end

function ZmqDevice:listSerial()
    -- body
    local serialArr = {}
    local serialStr = SerialEnum:List();
    for mt in string.gmatch(serialStr, "(.-);") do
        serialArr[#serialArr + 1] = mt;
    end

    return serialArr;
end

--[[
RepAddr: tcp://127.0.0.1:6666
PubAddr: tcp://127.0.0.1:7777
--]]
function ZmqDevice:bind(RepAddr, PubAddr)
    if self.type ~= 'zmqserver' then
        return false;
    end
    return self.obj:Bind(RepAddr, PubAddr) == 0;
end

function ZmqDevice:isOpen()
    return self.obj:IsOpen()
end

function ZmqDevice:open(addrOrCom) -- Type:string example:"127.0.0.1:7601"(tcp) "COM3"(winsow serial) "/dev/cu.usbserial-AQ00Q62C"(mac serial)
    return self.obj:Open(addrOrCom) == 0;
end

function ZmqDevice:close()
    return self.obj:Close();
end

function ZmqDevice:openLogFile(logPath1, logPath2)
    return self.obj:OpenLogFile(logPath1, logPath2);
end

function ZmqDevice:writeLog(log)
    return self.obj:WriteLog(log);
end

function ZmqDevice:closeLogFile()
    return self.obj:CloseLogFile();
end

function ZmqDevice:setFlowControl(mode, RtsOn, DtrOn)
    if self.type ~= 'serial' then
        return false;
    end

    local modeList = {
        None    = 0,
        CtsRts  = 1,
        CtsDtr  = 2,
        DsrRts  = 3,
        DsrDtr  = 4,
        XonXoff = 5,
    }
    local sMode = modeList[mode]
    assert(sMode, "invalid mode: "..tostring(mode))
    return self.obj:SetFlowControl(sMode, RtsOn, DtrOn);
end

function ZmqDevice:updateFlowControl(mode, RtsOn, DtrOn)
    if self.type ~= 'serial' then
        return false;
    end

    local modeList = {
        None    = 0,
        CtsRts  = 1,
        CtsDtr  = 2,
        DsrRts  = 3,
        DsrDtr  = 4,
        XonXoff = 5,
    }
    local sMode = modeList[mode]
    assert(sMode, "invalid mode: "..tostring(mode))
    return self.obj:UpdateFlowControl(sMode, RtsOn, DtrOn);
end

function ZmqDevice:setSerialPort(setting) -- "115200,n,8,1"
    if self.type ~= 'serial' then
        return false;
    end

    return self.obj:SetSetting(setting);
end

function ZmqDevice:updateSetting(setting) -- Type:string example:"115200,n,8,1"
    if self.type ~= 'serial' then
        return false;
    end

    return self.obj:UpdateSetting(setting);
end

function ZmqDevice:SetLuaCallBack(rFuncPt) -- Type:string example:"115200,n,8,1"
    if self.type ~= 'zmqserver' then
        return false;
    end

    return self.obj:SetLuaCallBack(rFuncPt);
end

function ZmqDevice:clearBuffer()
    return self.obj:ClearBuffer();
end

function ZmqDevice:setLogLineEnd(Regex)
    return self.obj:SetLogLineEnd(tostring(Regex));
end

function ZmqDevice:setDetectString(Regex) -- Type:string example:"\r\n"
    self.obj:SetDetectLength(0)
    return self.obj:SetDetectString(Regex)
end

function ZmqDevice:setBufferFilePath(filePath)
    return self.obj:SetBufferFilePath(filePath)
end

function ZmqDevice:setDetectString2(Regex) -- Type:string example:"\r\n"
    self.obj:SetDetectLength(0)
    return self.obj:SetDetectString2(Regex)
end

function ZmqDevice:setDetectLength(length)
    self.obj:SetDetectString("")
    self.obj:SetDetectString2("")
    return self.obj:SetDetectLength(length);
end

function ZmqDevice:waitForString(timeout)
    if not self:isOpen() then
        print("ZmqDevice:WaitForString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    return self.obj:WaitDetect(timeout)
end

function ZmqDevice:waitForLength(timeout)
    if not self:isOpen() then
        print("ZmqDevice:WaitForLength:device not open(" .. self.deviceName .. ")");
        return false;
    end

    return self.obj:WaitDetectLength(timeout)
end

function ZmqDevice:getTerminalString()
    return self.terminal;
end

function ZmqDevice:setTerminalString(Regex)
    self.terminal = Regex;
end

function ZmqDevice:writeString(str)
    if not self:isOpen() then
        print("ZmqDevice:writeString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    print(self.deviceName .. " Send:", str);
    local cnt = self.obj:WriteString(str .. self.terminal);
    return cnt > 0;
end

function ZmqDevice:writeBytes(str, len)
    if not self:isOpen() then
        print("ZmqDevice:WriteBytes:device not open(" .. self.deviceName .. ")");
        return false;
    end

    print(self.deviceName .. " Send:", str);
    local cnt = self.obj:WriteBytes(str, len);
    return cnt > 0;
end

-- sample : "0x32 0x22 0x44"
function ZmqDevice:writeHexString(str)
    if not self:isOpen() then
        print("ZmqDevice:WriteHexString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    local temp = str .. " ";

    local cmd = "";
    local len = 0;
    for v in string.gmatch(temp, "([0xX]+%x+) ") do
        cmd = cmd .. string.char(tonumber(v));
        len = len + 1;
    end

    print(self.deviceName .. " Send hex data:", str);
    local cnt = self.obj:WriteBytes(cmd, len);
    return cnt > 0;
end

function ZmqDevice:readString()
    local ret = self.obj:ReadString();
    print(self.deviceName .. " Recv:", tostring(ret));
    return ret
end

function ZmqDevice:readBufferFile()
    return self.obj:ReadBufferFile();
end

-- sample : "0x32 0x22 0x44 "
function ZmqDevice:readHexString()
    local ret = self.obj:ReadHexString();
    print(self.deviceName .. " Recv hex data:", tostring(ret));
    return ret
end

function ZmqDevice:createIPC(reply, publisher)
    return self.obj:CreateIPC(reply, publisher);
end

function ZmqDevice:setRepOpt(needReply, timeout)
    return self.obj:SetRepOpt(needReply, timeout);
end

function ZmqDevice:setPubOpt(needPub)
    return self.obj:SetPubOpt(needPub);
end

function ZmqDevice:setKeepAliveTime(timeout_ms)
    if self.type ~= 'serial' then
        return false;
    end

    return self.obj:SetKeepAliveTime(timeout_ms);
end

function ZmqDevice:getAliveStatus()
    return self.obj:GetAliveStatus();
end

function ZmqDevice:waitReadString(timeout)
    self:waitForString(timeout);
    return self:readString();
end

function ZmqDevice:sendReceive(cmd, timeout)
    if not self:isOpen() then
        print("ZmqDevice:sendReceive:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:writeString(cmd);
    self:waitForString(timeout);
    return self:readString();
end

function ZmqDevice:sendReceiveEx(cmd, bufferFile, timeout)
    if not self:isOpen() then
        print("ZmqDevice:sendReceive:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:setBufferFilePath(bufferFile)
    self:writeString(cmd);
    self:waitForString(timeout);
    self:readBufferFile()

    local f = io.open(bufferFile, "r")
    if f == nil then 
        return ""  
    end
    local ret = f:read("*all")
    f:close()
    print(self.deviceName .. " Recv:", tostring(ret));
    return ret
end

function ZmqDevice:sendReceiveHex(cmd, timeout)
    if not self:isOpen() then
        print("ZmqDevice:sendReceiveHex:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:writeHexString(cmd);
    self:waitForLength(timeout);
    return self:readHexString();
end

function ZmqDevice:sendReceiveHexEx(cmd, timeout)
    if not self:isOpen() then
        print("ZmqDevice:sendReceiveHexEx:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:writeHexString(cmd);
    self:waitForString(timeout);
    return self:readHexString();
end

function ZmqDevice:getDeviceComList()
     local ret = self.obj:GetCOMDeviceList();
     return ret
end

return ZmqDevice
