print("< instrument.MixTestFunction > Load MixTestFunction.lua!!!!!!....")
local dkjson = require("dkjson") -- 需要先安装dkjson库
local MixTestFunction = {}
local testResult = {}
local MIX = require("instrument.MIX")
-- local power = require("instrument.PowerDP932A")
-- local power = require("TM.Driver_CAL.instrument.PowerDP932A")


-- function MixTestFunction.testOpen(sequence)
--     local PowerDP932A = require("instrument.PowerDP932A")

--     local psu = PowerDP932A:new("MyPowerSupply")
--     local address = CONFIG.INS_ADDR["DP932A_deviceName"] or "TCPIP::169.254.1.37::INSTR"

--     if not psu:open(address) then
--         print("Failed to connect to DP932A")
--         return
--     end

--     print("psu", psu)

--     local response = psu:sendReceive("*IDN?", 3000)
--     print("Device Info:", response)

-- end






function MixTestFunction.getFWVersion(sequence)
    local testAPI = "xavier.fw_version"
    local result = MIX.sendRpcCmd(testAPI)
    if result then
        return result["MIX_FW_PACKAGE"]
    end
    return false
end

function MixTestFunction.getSN(sequence)
    local testAPI = "base_board.read_serial_number"
    local result = MIX.sendRpcCmd(testAPI)
    if result then
        return result
    end
    return false
end
function MixTestFunction.X2823_Test(sequence)
    local testItem = tostring(sequence and sequence.param1);
    if testItem == "nil" then
        print("< instrument.MixTestFunction > resetRelay param is nil")
        return false
    end
    local testAPI = "phonex282xhh."..testItem
    testResult = {}
    local result
    if testItem == "cocp_protect" then
        result = MIX.sendRpcCmd(testAPI, {15400,12200}, nil, 60000)
    elseif testItem == "docp_protect" then
        result = MIX.sendRpcCmd(testAPI, {16800, 14300}, nil, 60000)
    elseif testItem == "over_charge" then
        result = MIX.sendRpcCmd(testAPI, {4555,4535,4555,4530}, nil, 80000)
    elseif testItem == "over_discharge" then
        result = MIX.sendRpcCmd(testAPI, {2335, 2265, 2335, 2265}, nil, 80000)
    elseif testItem == "short_protect" then
        result = MIX.sendRpcCmd(testAPI, {37600,33100}, nil, 80000)
    else
        result = MIX.sendRpcCmd(testAPI, nil, nil, 60000)
    end

    if type(result) == "table" then
        testResult = result
        return true
    end
    print(result)
    return false
end



function MixTestFunction.X3316_Test(sequence)
    local testItem = tostring(sequence and sequence.param1);
    if testItem == "nil" then
        print("< instrument.MixTestFunction > resetRelay param is nil")
        return false
    end
    local testAPI = "watchx331x."..testItem
    testResult = {}
    local result
    if testItem == "cocp_protect" then
        result = MIX.sendRpcCmd(testAPI, {2222,1333, 39, 3.5, 4}, nil, 50000)
    elseif testItem == "docp_protect" then
        result = MIX.sendRpcCmd(testAPI, {3636,2286, 39, 3.5, 4}, nil, 50000)
    elseif testItem == "over_charge" then
        result = MIX.sendRpcCmd(testAPI, {4485,4465,4485,4455,4916,4},nil, 80000)
    elseif testItem == "over_discharge" then
        result = MIX.sendRpcCmd(testAPI, {2430,2360,2430,2360,39,5}, nil, 80000)
    elseif testItem == "charging_0v" then
        result = MIX.sendRpcCmd(testAPI, {1600,1500,5},nil, 50000)
    elseif testItem == "vpackmin_test" then
        result = MIX.sendRpcCmd(testAPI, {1000, 0}, nil, 50000)
    elseif testItem == "otp" then
        result = MIX.sendRpcCmd(testAPI, {4923}, nil, 50000)
    elseif testItem == "short_protect" then
        result = MIX.sendRpcCmd(testAPI, {9100,6660,3000,650,3}, nil, 100000)
    else
        result = MIX.sendRpcCmd(testAPI, nil, nil, 50000)
    end

    if type(result) == "table" then
        testResult = result
        return true
    end
    print(result)
    return false
end


function MixTestFunction.getResultfromTable(sequence)
    local testItem = tostring(sequence and sequence.param1);
    if testItem == "nil" then
        print("< instrument.MixTestFunction > resetRelay param is nil")
        return false
    end
    if type(testResult) ~= "table" then
        return nil, "错误：数据源不是有效的表结构"
    end
    local value = testResult[testItem]
    if value == nil then
        return nil, "错误：键 '"..testItem.."' 不存在"
    end
    -- 检查值是否为数组（根据数据结构要求）
    if type(value) ~= "table" or #value < 2 then
        return nil, "错误：键 '"..testItem.."' 的值格式不正确"
    end
    if value[2] == "us" then
        return value[1] / 1000
    end
    return value[1]
end

function MixTestFunction.Reset(sequence)
    MIX.sendRpcCmd("base_board.reset")
    MIX.sendRpcCmd("psu010_module.reset")
    MIX.sendRpcCmd("psu009_module.reset")
    MIX.sendRpcCmd("sib_board.reset")
    MIX.sendRpcCmd("dmm007_module.reset")
    return true
end


function MixTestFunction.base_board_io_set(sequence)
    local testItem = tostring(sequence and sequence.param1);
    local result1 = MIX.sendRpcCmd("base_board.io_set",{testItem.."=1"},nil,1000)
    os.execute("timeout /t 0 /nobreak >nul")
    local result2 = MIX.sendRpcCmd("base_board.io_set",{testItem.."=0"},nil,1000)
    if result1 == "done" and result2 == "done" then
        return true
    end
    return false
end

function MixTestFunction.sib_board_io_set(sequence)
    local testItem = tostring(sequence and sequence.param1);
    local result1 = MIX.sendRpcCmd("sib_board.io_set",{testItem.."=1"},nil,1000)
    os.execute("timeout /t 0 /nobreak >nul")
    local result2 = MIX.sendRpcCmd("sib_board.io_set",{testItem.."=0"},nil,1000)
    if result1 == "done" and result2 == "done" then
        return true
    end
    return false
end



function MixTestFunction.PW07_Reset(sequence)
    MIX.sendRpcCmd("base_board.reset")
    MIX.sendRpcCmd("adaptor_board.rest")
    return true
end

function MixTestFunction.PW07_getSN(sequence)
    local testAPI = "adaptor_board.read_serial_number"
    local result = MIX.sendRpcCmd(testAPI)
    if result then
        return result
    end
    return false
end

function MixTestFunction.PW07PC_X2823_Test(sequence)
    local testItem = tostring(sequence and sequence.param1);
    if testItem == "nil" then
        print("< instrument.MixTestFunction > resetRelay param is nil")
        return false
    end
    local testAPI = "bmu."..testItem
    testResult = {}
    local result

    if testItem == "cocp_protect" then
        result = MIX.sendRpcCmd(testAPI, {15400,12200}, nil, 50000)
    elseif testItem == "docp_protect" then
        result = MIX.sendRpcCmd(testAPI, {16800,14300}, nil, 50000)
    elseif testItem == "over_charge" then
        result = MIX.sendRpcCmd(testAPI, {4555,4535,4555,4530},nil, 80000)
    elseif testItem == "over_discharge" then
        result = MIX.sendRpcCmd(testAPI, {2335, 2265, 2335, 2265}, nil, 80000)
    elseif testItem == "vpackmin_test" then
        result = MIX.sendRpcCmd(testAPI, {1000, 0}, nil, 50000)
    elseif testItem == "short_protect" then
        result = MIX.sendRpcCmd(testAPI, {37600,33100}, nil, 100000)
    else
        result = MIX.sendRpcCmd(testAPI, nil, nil, 50000)
    end

    if type(result) == "table" then
        testResult = result
        return true
    end
    print(result)
    return false
end

function MixTestFunction.adaptor_init(sequence)
    MIX.sendRpcCmd("psu004_module.post_power_on_init")
    MIX.sendRpcCmd("base_board.reset")
    local result = MIX.sendRpcCmd("adaptor_board.post_power_on_init")
    if result == "null" then
        return true
    end
    return false
end



print("< instrument.MixTestFunction > Load MixTestFunction.lua successful!!!!!!....")

return MixTestFunction
