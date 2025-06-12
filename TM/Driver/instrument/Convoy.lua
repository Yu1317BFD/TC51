print("< instrument.Convoy > Load Convoy.lua!!!!!!....")
local convoyDevice = require("console.MIXRPCClientEx"):new("MIX_Convoy", CONFIG.MIX_VERSION)
local Convoy = {}

local MIX = require("instrument.MIX")

function Convoy.connect()
    local address = string.format("%s:%d",CONFIG.RPC_ADDRESS_BASE[args.id + 1],
                                          7800)
    if not convoyDevice:open(address) then
        error("MIX.connectRpc > RPC Port connect Fail (xxxx)")
        return false
    end
    print("MIX.connectRpc > PRC Port connect successfully")
    return true
end


local function sendRpcCmd(method, args, kwargs, timeout)
    if not method then
        print("MIX.sendRpcCmd: Could not find the command, please enter the correct command key.")
        return false
    end
    local response = convoyDevice:rpc(method, args, kwargs, 10000)
    local len = 0
    if type(response) == "table" then
        for i, v in pairs(response) do
            len = len + 1
        end
    else
        len = #tostring(response)
    end
    -- If the return value is null, false is returned
    if not response or len == 0 then
        print("MIX.sendRpcCmd response is NULL. return false.")
        return false
    else
        return response
    end
end

function Convoy.readSensorState(sensor)
    readCmd = 'convoy.'..'read_cylinder_sensor'
    local ret = sendRpcCmd(readCmd)
    return ret[sensor]
end

function Convoy.getDoubleButtonState()
    ret = Convoy.readSensorState("start_button_state")
    return tostring(ret)
end

function Convoy.getResetButtonState()
    ret = Convoy.readSensorState("reset_button_state")
    return tostring(ret)
end


function Convoy.closeRpcClient()
    return convoyDevice:close();
end


function Convoy.fixtureCtrl(sequence)
    local motion = tostring(sequence and sequence.param1); -- SIB_BOARD
    if motion == "nil" then
        print("< instrument.Convoy > resetRelay param is nil")
        return false
    end
    local fixtureMotion = "convoy."..motion
    local result = sendRpcCmd(fixtureMotion)
    if string.find(result,"done") then
        return "--PASS--"
    end
    return false
end

print("< instrument.Convoy > Load Convoy.lua successful!!!!!!....")

return Convoy
