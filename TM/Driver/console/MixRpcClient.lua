local MixRpcClient = {}
require "lfs"
require "libScopeDataPath"
local json = require("dkjson")
local RpcClientTable = {}
function MixRpcClient.createRcpClient(DeviceName)
    if RpcClientTable[DeviceName] then
        print("createRcpClient : RcpClient Device has been existed : ", DeviceName);
        return RpcClientTable[DeviceName];
    end

    local device = CScopeDataPath:new();
    if device then
        RpcClientTable[DeviceName] = device;
    end
    return device;
end

function MixRpcClient.deleteRcpClient(DeviceName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("deleteRcpClient : can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    device:Close();
    RpcClientTable[DeviceName] = nil;
    return
end

function MixRpcClient.deleteAllClient()
    for k, v in pairs(MixRpcClient.RpcClientTable) do
        v:Close();
    end
end

function MixRpcClient.setProcessorName(DeviceName, processname)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("setProcessorName : can not fond device name(" .. DeviceName .. ")\n");
        return false;
    end

    return device:setDataProcessor(processname);
end

function MixRpcClient.connectRpcClient(DeviceName, ip, port)
    local requester = ip .. ":" .. tostring(port)
    local receiver = ip .. ":1" .. tostring(port)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("RcpSocketConnect : can not fond device name(" .. DeviceName .. ")\n");
        return false;
    end

    os.execute("ping -c 3 " .. ip);
    local ret = device:setDataloggerConfig(requester, receiver);
    local publisherPort = tonumber(CONFIG.FIX_ZMQ_REQ_SVR_BASE_PORT) + CONFIG.ID

    print("realy to set pub", CONFIG.FIX_ZMQ_REQ_SVR_ADDRESS .. ":" .. tostring(publisherPort))
    device:setPublisher(CONFIG.FIX_ZMQ_REQ_SVR_ADDRESS .. ":" .. tostring(publisherPort))

    print("< MIX Client > MIX Port connect to: " .. tostring(ip) .. ":" .. tostring(port))
    if ret == 1 then
        return false
    end
    return true
end

function MixRpcClient.closeRcpClient(DeviceName)
    local device = RpcClientTable[DeviceName]
    if Client == nil then
        device("closeRcpClient : can not fond device name(" .. DeviceName .. ")\n");
        return;
    end
    return device:Close();
end

function MixRpcClient.sendRpcCmd(DeviceName, method, args, kwargs, Timeout_ms)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("sendRpcCmd: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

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

    local str = device:rpc(method, args, kwargs, Timeout_ms);
    print("str=", tostring(str))
    if (string.match(str, "RPCError")) then
        str = nil;
    end
    if str and
        ((string.match(str, "%[") and string.match(str, "%]")) or (string.match(str, "%{") and string.match(str, "%}"))) then
        if json.decode(str) and json.decode(str) ~= 0 then
            return json.decode(str);
        end
    end
    return str;
end

function MixRpcClient.initWithEndpoint(DeviceName, ip, port)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        return true
    end
    local requester = ip .. ":" .. tostring(port)
    local receiver = ip .. ":1" .. tostring(port)
    device:setDataloggerConfig(requester, receiver);
end

function MixRpcClient.isServerReady(DeviceName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        return false
    end
    return device:isServerReady();
end

function MixRpcClient.openProcessor(DeviceName, name, argsch, kwargs)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("openProcessor: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end
    argsch = argsch and json.encode(argsch) or '[]'
    kwargs = kwargs and json.encode(kwargs) or '{}'
    return device:open(name, argsch, kwargs);
end

function MixRpcClient.startProcessor(DeviceName, outputFileName, rawDataFileName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("startProcessor: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    return device:start(outputFileName, rawDataFileName);
end

function MixRpcClient.stopProcessor(DeviceName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("stopProcessor: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    return device:stop();
end

function MixRpcClient.reset(DeviceName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("reset: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    return device:reset()
end

function MixRpcClient.isReadGoing(DeviceName)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("isReadGoing: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    return device:isReadGoing();
end

function MixRpcClient.setDataProcessConfig(DeviceName, config)
    local device = RpcClientTable[DeviceName]
    if device == nil then
        print("setDataProcessConfig: can not fond device name(" .. DeviceName .. ")\n");
        return;
    end

    return device:setDataProcessConfig(config);
end

return MixRpcClient
