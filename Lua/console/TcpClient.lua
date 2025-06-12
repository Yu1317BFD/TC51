-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libTcpClient2Lua")
print("load libTcpClient2Lua.dylib")
local CommInterface = require("console.CommInterface")
local TcpClient = CommInterface:inherit()
TcpClient.deviceList = {};
TcpClient.deviceName = "BaseTcpDevice";
TcpClient.version = "0.0.0"
TcpClient.terminal = "\r\n";

function TcpClient:getVersion()
    return libTcpClient2Lua.TcpClient2Lua.GetVersion()
end

function TcpClient:new(deviceName, serverClient)
    if TcpClient.deviceList[deviceName] then
        return TcpClient.deviceList[deviceName];
    end
    
    local clone = self:inherit()
    clone.deviceName = deviceName;
    clone.obj = serverClient or libTcpClient2Lua.TcpClient2Lua();
    TcpClient.deviceList[deviceName] = clone;
    return clone;
end

function TcpClient:delete()
    if self.obj then
        self.obj:Close()
        self.obj = nil
    end

    if TcpClient.deviceList[self.deviceName] then
        TcpClient.deviceList[self.deviceName] = nil
    end
end

function TcpClient:deleteAll()
    for k, v in pairs(TcpClient.deviceList) do
        v:delete();
    end
end

function TcpClient:setDetectCallBack(detectString, rFuncPt)
    if self.obj == nil then
        print("TcpClient:setDetectCallBack error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetDetectCallBack(detectString, rFuncPt, self)
end

function TcpClient:startLoopThread(pData, pLen, delayMs)
    if self.obj == nil then
        print("TcpClient:startLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StartLoopThread(pData, pLen, delayMs)
end

function TcpClient:stopLoopThread()
    if self.obj == nil then
        print("TcpClient:StopLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StopLoopThread()
end

if (...) == nil then
    local TestDevice = TcpClient:new("TestTcpDevice")
    local addrOrComm = "127.0.0.1:7600"
    TestDevice:testEntry(addrOrComm)
    TestDevice:delete()
end

return TcpClient
