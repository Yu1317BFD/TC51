-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libZmqClient2Lua")
print("load libZmqClient2Lua.dylib")
local CommInterface = require("console.CommInterface")
local ZmqClient = CommInterface:inherit()
ZmqClient.deviceList = {};
ZmqClient.deviceName = "ZMQCDevice";
ZmqClient.version = "0.0.0"
ZmqClient.terminal = "\r\n";

function ZmqClient:getVersion()
    return libZmqClient2Lua.ZmqClient2Lua.GetVersion()
end

function ZmqClient:new(deviceName)
    if ZmqClient.deviceList[deviceName] then
        return ZmqClient.deviceList[deviceName];
    end

    local clone = self:inherit()
    clone.deviceName = deviceName;
    clone.obj = libZmqClient2Lua.ZmqClient2Lua();
    ZmqClient.deviceList[deviceName] = clone;
    return clone;
end

function ZmqClient:delete()
    if self.obj then
        self.obj:Close()
        self.obj = nil
    end

    if ZmqClient.deviceList[self.deviceName] then
        ZmqClient.deviceList[self.deviceName] = nil
    end
end

function ZmqClient:deleteAll()
    for k, v in pairs(ZmqClient.deviceList) do
        v:delete()
    end
end

function ZmqClient:setReqTimeout(timeout)
    if self.obj == nil then
        print("ZmqClient:setReqTimeout error: invoke 'new' to create instance first!");
        return nil
    end
    
    return self.obj:SetReqTimeout(timeout)
end

function ZmqClient:setDeviceName(deviceName)
    if self.obj == nil then
        print("ZmqClient:setDeviceName error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetDeviceName(deviceName)
end

function ZmqClient:getDeviceName()
    if self.obj == nil then
        print("ZmqClient:getDeviceName error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:GetDeviceName()
end

function ZmqClient:setDetectCallBack(detectString, rFuncPt)
    if self.obj == nil then
        print("ZmqClient:setDetectCallBack error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetDetectCallBack(detectString, rFuncPt, self)
end

function ZmqClient:startLoopThread(pData, pLen, delayMs)
    if self.obj == nil then
        print("ZmqClient:startLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StartLoopThread(pData, pLen, delayMs)
end

function ZmqClient:stopLoopThread()
    if self.obj == nil then
        print("ZmqClient:StopLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StopLoopThread()
end

if (...) == nil then
    local TestDevice = ZmqClient:new("TestZmqCDevice")
    local addrOrComm = "tcp://127.0.0.1:6666;tcp://127.0.0.1:16666"
    TestDevice:testEntry(addrOrComm)
    TestDevice:delete()
end

return ZmqClient
