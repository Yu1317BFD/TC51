-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libZmqServer2Lua")
print("load libZmqServer2Lua.dylib")
local CommInterface = require("console.CommInterface")
local ZmqServer = CommInterface:inherit()
ZmqServer.deviceList = {};
ZmqServer.deviceName = "ZMQSDevice";
ZmqServer.version = "0.0.0"
ZmqServer.terminal = "\r\n";

function ZmqServer:getVersion()
    return libZmqServer2Lua.ZmqServer2Lua.GetVersion()
end

function ZmqServer:new(deviceName)
    if ZmqServer.deviceList[deviceName] then
        return ZmqServer.deviceList[deviceName];
    end

    local clone = self:inherit()
    clone.deviceName = deviceName;
    clone.obj = libZmqServer2Lua.ZmqServer2Lua();
    ZmqServer.deviceList[deviceName] = clone;
    return clone;
end

function ZmqServer:delete()
    if self.obj then
        self.obj:Close()
        self.obj = nil
    end

    if ZmqServer.deviceList[self.deviceName] then
        ZmqServer.deviceList[self.deviceName] = nil
    end
end

function ZmqServer:deleteAll()
    for k, v in pairs(ZmqServer.deviceList) do
        v:delete()
    end
end

function ZmqServer:bind(repAndPubAddr)
    if self.obj == nil then
        print("ZmqServer:bind error: invoke 'new' to create instance first!");
        return nil
    end

    return self:open(repAndPubAddr);
end

--[[
RepAddr: tcp://127.0.0.1:6666
PubAddr: tcp://127.0.0.1:7777
--]]
function ZmqServer:bindEx(RepAddr, PubAddr)
    local repAndPubAddr = string.format("%s;%s",RepAddr, PubAddr)
    return self:bind(repAndPubAddr);
end

function ZmqServer:unBind()
    if self.obj == nil then
        print("ZmqServer:unBind error: invoke 'new' to create instance first!");
        return nil
    end

    return self:close();
end

function ZmqServer:setDeviceName(deviceName)
    if self.obj == nil then
        print("ZmqServer:setDeviceName error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetDeviceName(deviceName)
end

function ZmqServer:getDeviceName()
    if self.obj == nil then
        print("ZmqServer:getDeviceName error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:GetDeviceName()
end

function ZmqServer:setLuaCallBack(rFuncPt)
    if self.obj == nil then
        print("ZmqServer:setLuaCallBack error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetLuaCallBack(rFuncPt, self);
end

if (...) == nil then
    local TestDevice = ZmqServer:new("TestZmqSDevice")
    local addrOrComm = "tcp://127.0.0.1:6666;tcp://127.0.0.1:16666"
    TestDevice:testEntry(addrOrComm)
    TestDevice:delete()
end

return ZmqServer
