local MIXRPCClientEx = {}
-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
local json = require("dkjson")
require("libMIXRPCClientEx")
print("load libMIXRPCClientEx.dylib")
MIXRPCClientEx.deviceList = {}
MIXRPCClientEx.deviceName = "BaseDevice"
MIXRPCClientEx.version = "0.0.0"
MIXRPCClientEx.obj = nil

function MIXRPCClientEx:getVersion()
    return libMIXRPCClientEx.MIXRPCClientEx.getVersion()
end

function MIXRPCClientEx:inherit()
    local clone = {}
    for k, v in pairs(self) do
        clone[k] = v
    end
    return clone
end

function MIXRPCClientEx:new(deviceName, mixVersion)
    if MIXRPCClientEx.deviceList[deviceName] then
        return MIXRPCClientEx.deviceList[deviceName]
    end

    local clone = self:inherit()
    clone.deviceName = deviceName
    clone.obj = libMIXRPCClientEx.MIXRPCClientEx(mixVersion or "7.0")
    MIXRPCClientEx.deviceList[deviceName] = clone
    return clone
end

function MIXRPCClientEx:delete()
    if self.obj then
        self.obj:close()
        -- self.obj:delete()
        self.obj = nil
    end

    if MIXRPCClientEx.deviceList[self.deviceName] then
        MIXRPCClientEx.deviceList[self.deviceName] = nil
    end
end

function MIXRPCClientEx:deleteAll()
    for k, v in pairs(MIXRPCClientEx.deviceList) do
        v:delete()
    end
end

function MIXRPCClientEx:open(address)
    return 0 == self.obj:open(address)
end

function MIXRPCClientEx:isOpen()
    return self.obj:isOpen()
end

function MIXRPCClientEx:close()
    return 0 == self.obj:close()
end

function MIXRPCClientEx:isServerReady()
    return self.obj:isServerReady()
end

function MIXRPCClientEx:getServerMode()
    return self.obj:getServerMode()
end

function MIXRPCClientEx:rpc(method, args, kwargs, timeout)
    if args and #args == 0 then
        args = '[]'
    else
        args = (args and json.encode(args)) or '[]'
    end

    if kwargs and #kwargs == 0 then
        kwargs = '{}'
    else
        kwargs = (kwargs and json.encode(kwargs)) or '{}'
    end

    timeout = timeout or 3000

    local sendStr = string.format("method:%s args:%s kwargs:%s timeout:%s", method, args, kwargs, tostring(timeout))
    print("MIXRPCClientEx:rpc send:", sendStr)
    local retStr = self.obj:rpc(method, args, kwargs, timeout)
    print("MIXRPCClientEx:rpc recv:", tostring(retStr))
    if retStr == "" or retStr == nil then
        return nil
    end
    if ((string.match(retStr, "%[") and string.match(retStr, "%]")) or
        (string.match(retStr, "%{") and string.match(retStr, "%}"))) then
        return json.decode(retStr);
    end

    return tonumber(retStr) or retStr
end

if (...) == nil then
    local rpcObj = MIXRPCClientEx:new("testRPC")
    if rpcObj:open("127.0.0.1:7801") then
        local ret = rpcObj:rpc("Xavier.get_rtc")
        print("ret",ret, type(ret))
        local array = rpcObj:rpc("Xavier.get_array")
        print("array",array, type(array))
        local dict = rpcObj:rpc("Xavier.get_dict")
        print("dict",dict, type(dict))
        local str = rpcObj:rpc("Xavier.get_string")
        print("str",str, type(str))
        rpcObj:close()
    end

    rpcObj:delete()
end


return MIXRPCClientEx

