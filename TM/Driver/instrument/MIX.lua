print("< instrument.MIX > Load MIX.lua!!!!!!....")
local MIX = {}
local mixDevice = require("console.MIXRPCClientEx"):new("MIX_RPC", CONFIG.MIX_VERSION)

function MIX.connectRpc()
    local address = string.format("%s:%d",CONFIG.RPC_ADDRESS_BASE[args.id + 1],
                                          7801)
    if not mixDevice:open(address) then
        error("MIX.connectRpc > RPC Port connect Fail (xxxx)")
        return false
    end
    print("MIX.connectRpc > PRC Port connect successfully")
    return true
end

function MIX.sendRpcCmd(method, args, kwargs, timeout)
    if not method then
        print("MIX.sendRpcCmd: Could not find the command, please enter the correct command key.")
        return false
    end
    local response = mixDevice:rpc(method, args, kwargs, timeout)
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

function MIX.closeRpcClient()
    return mixDevice:close();
end

print("< instrument.MIX > Load MIX.lua successful !!!...")

return MIX

