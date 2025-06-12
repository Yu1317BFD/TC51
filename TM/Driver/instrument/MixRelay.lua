print("< instrument.MixRelay > Load MixRelay.lua!!!!!!....")
local MixRelay = {}

local MIX = require("instrument.MIX")

function MixRelay.resetRelay(sequence)
    local netName = tostring(sequence and sequence.param1); -- SIB_BOARD
    if netName == "nil" then
        print("< instrument.MixRelay > resetRelay param is nil")
        return false
    end

    local result = MIX.sendRpcCmd("relay.reset", {netName})
    return result
end

function MixRelay.switchRelay(sequence)
    local netName1 = tostring(sequence and sequence.param1);
    if netName1 == "nil" then
        print("< instrument.MixRelay > resetRelay param1 is nil")
        return false
    end

    local netName2 = tostring(sequence and sequence.param2);
    if netName2 == "nil" then
        netName2 = "CONNECT";
    end

    return MIX.sendRpcCmd("relay.switch", {netName1, netName2})
end

function MixRelay.turnOnRelay(sequence)
    local netName = tostring(sequence and sequence.param1);
    if netName == "nil" then
        print("< instrument.MixRelay > turnOnRelay param is nil")
        return false
    end

    return MixRelay.switchRelay({param1 = netName, param2 = "CONNECT"})
end

function MixRelay.turnOffRelay(sequence)
    local netName = tostring(sequence and sequence.param1);
    if netName == "nil" then
        print("< instrument.MixRelay > turnOnRelay param is nil")
        return false
    end

    return MixRelay.switchRelay({param1 = netName, param2 = "DISCONNECT"})
end

function MixRelay.setIO(sequence)
    local param = sequence.param1
    if not param or #param == 0 then
        print("< instrument.MixRelay > setIO param is nil")
        return false
    end

    return MIX.sendRpcCmd("io.set", {param})
end

function MixRelay.readIO(sequence)
    local param = tostring(sequence.param1)
    if not param or #param == 0 then
        print("< instrument.MixRelay > readIO param is nil")
        return false
    end
    local ret = MIX.sendRpcCmd("io.read", {param})
    return ret
end

function MixRelay.setIODir(sequence)
    local param = sequence.param1
    if not param or #param == 0 then
        print("< instrument.MixRelay > setIODir param is nil")
        return false
    end
    return MIX.sendRpcCmd("io.dir_set", {param})
end

function MixRelay.readIODir(sequence)
    local param = sequence.param1
    if not param or #param == 0 then
        print("< instrument.MixRelay > readIODir param is nil")
        return false
    end
    local ret = MIX.sendRpcCmd("io.dir_read", {param})
    return ret
end

print("< instrument.MixRelay > Load MixRelay.lua successful!!!!!!....")

return MixRelay
