print("< ARMCore > Load instrument.ARMCore.lua....")
local _ARM_ = {}
local DeviceName = "ARMCore_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
-- local armObj = ZmqDevice:new("COM6", "serial")
local parse_module = require("module.parse_module")
local arm_cmd_table = require("hw.ARMCommands")
local uuid = require("utils.uuid")
local time_utils = require("utils.time_utils")
local TMSync = require("TestContext.TMSync")
local TMPlugin = require("TestContext.TMPlugin")
local HWIO = require("hw.HWIO")
local sequence_utils = require("utils.sequence_utils")
local tc = require("TestContext.TestContext");
local stationStage = tc:GetStationStage();
local json = require("dkjson");
local common = require("utils.common")

local snHeader = "1234ABCD"
local valTable = { volt=0, curr=0 }
parse_module.init(DeviceName, arm_cmd_table, "done", "([+-]?%d*%.?%d*)", "(.+)")

_ARM_.batchConfig = {partName = "", vendorName = "", dateCode = "", reelCode = "", MCUType = ""}

local function onProcDataFuncBase(data)
    local io_level = _ARM_.sendCommand({param1 = "gpio_get (1,PB4)"})
    if io_level then
        io_level = tonumber(io_level)
    end

    if io_level == 0 then
        TMSync.TriggerStartTest()
        return true
    else
        TMPlugin.ShowErrorMsgBox(-2, "DUT osition")
        return false
    end
end

local function onProcDataFunc(data)
    local status, ret = xpcall(onProcDataFuncBase, debug.traceback, data)
    return ((status == true) and ret) or false;
end



function _ARM_.version()
    local ret = armObj:sendReceive("version", 1000);
    print("ret", ret)
    if not ret or ret == '' then
        return false
    end
    return true

end

function _ARM_.open(port, setting)
    print("====================================================>>>")
    print("       Opening ARM Core Board Port            ");
    print("Arm Device : ", armObj);
    armObj:setDetectString("(^_^)");
    armObj:setTerminalString("\r\n")
    armObj:setSerialPort(setting or "115200,n,8,1")
    if armObj:open(tostring(port)) then
        time_utils.delay(100);
        local ret = armObj:sendReceive("version", 1000);
        if not ret or ret == '' then
            return false
        end
        -- _ARM_.SetIO({param1="RESET",param2="CONNECT"});
        -- print("Arm Device FW version Info: ", tostring(ret));
        -- print("       Opening ARM Core Board successful           ");
        -- if tc:GetStationStage() == "ML" then
        --     local ret = _ARM_.readStrEEProm("0x00","0x00","0x0f")
        --     local FixID = string.match(ret,".+Read:(.-)\r")
        --     tc.FixtureId = FixID
        -- end
        return true;
    else
        print("       Opening ARM Core Board fail           ");
        return false;
    end
end

function  _ARM_.writeStrEEProm(addr1,addr2,dataLength,data)
    local writeStrEEPromCmd = "EEPROM WRITE(I2C2,0xa0,2,"..tostring(addr1)..","..tostring(addr2)..","..tostring(dataLength)..","..tostring(data)..")"
    return armObj:sendReceive(writeStrEEPromCmd, 1000);
end

function  _ARM_.readStrEEProm(addr1,addr2,dataLength)
    local readStrEEPromCmd = "EEPROM READ(I2C2,0xa0,2,"..tostring(addr1)..","..tostring(addr2)..","..tostring(dataLength)..")"
    return armObj:sendReceive(readStrEEPromCmd, 1000);
end

function _ARM_.getBatchConfig(sequence)
    _ARM_.batchConfig = TMSync.GetBatchConfig()
    if type(_ARM_.batchConfig) ~= "table" then
        return "--FAIL--GetBatchConfig Fail"
    else
        return true
    end
end

function _ARM_.getBatchData(sequence)
    local key = sequence and sequence.param1
    local data = _ARM_.batchConfig[key]
    if not data or data == "" then
        return "--FAIL--No value for key '" .. key .. "'"
    end
    return data;
end

function _ARM_.showLed(sequence)
    local res = sequence and sequence.param1
    if res == "TRUE" then
        _ARM_.sendCommand({param1 = "resetio"})
        time_utils.delay(100)
        _ARM_.sendOnly({param1 = "LED_DISP (G)"})
    else
        _ARM_.sendCommand({param1 = "resetio"})
        time_utils.delay(100)
        _ARM_.sendOnly({param1 = "LED_DISP (R)"})
    end
    return true
end

function _ARM_.close()
    print("====================================================>>>")
    print("       Close ARM Core Port         ")
    print("ARM Core Device Name is: ", DeviceName);
    armObj:close();
    armObj:delete();
    print("       Close ARM Core Port complete      ")
    print("<<<====================================================")
    return true;
end

function _ARM_.sendCommand(sequence)
    local cmd = string.gsub(tostring(sequence.param1), "*", ",")
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local response = armObj:sendReceive(cmd, timeout);
    local ret = parse_module.parseResponse(DeviceName, cmd, response, sequence.unit)
    print("ARM parse ret", ret)
    if ret == "done" then
        ret = true
    end
    return ret
end

function _ARM_.measVol(sequence)
    -- MeasVolt INT_ADC_1: 3.298 V 
    -- (^_^)
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = "MEAS VOL:"
    local response = armObj:sendReceive(cmd, timeout) or ""
    local val,unit = string.match(response,":%s*([%d%.%+%-]+)%s*([%w]+)")
    if not val then
        return "--FAIL--No Value"
    end
    if unit ~= nil then
        return sequence_utils.convert_units(val, unit, sequence.unit)
    end
    return val
end

function _ARM_.measVol_CC(sequence)
    -- MeasVolt INT_ADC_1: 3.298 V 
    -- (^_^)
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = "MEAS VOL:"
    local response = armObj:sendReceive(cmd, timeout) or ""
    local val,unit = string.match(response,":%s*([%d%.%+%-]+)%s*([%w]+)")
    if not val then
        return "--FAIL--No Value"
    end
    if unit ~= nil then
        local ret = sequence_utils.convert_units(val, unit, sequence.unit)
        if ret ~= 0 then
            ret = ret*2
        end
        return ret
    end
    return val
end

function _ARM_.switchIdleMode(sequence)
    local delay = (sequence and sequence.param1 and tonumber(sequence.param1)) or 3000;
    local response = TMSync.WriteString2Ecb("button press") 
    time_utils.delay(delay)
    local response = TMSync.WriteString2Ecb("button release")
    if response then
        return response:gsub("%s","")
    end
    print("switchIdleMode press:",response)
    return false
end

function _ARM_.buttonPress(sequence)
    local response = TMSync.WriteString2Ecb("button press")
    return response:gsub("%s","")
end

function _ARM_.buttonRelease(sequence)
    local response = TMSync.WriteString2Ecb("button release")
    return response:gsub("%s","")
end

function _ARM_.usbcPress(sequence)
    response = TMSync.WriteString2Ecb("usbc press")
    return response
end

function _ARM_.usbcRelease(sequence)
    response = TMSync.WriteString2Ecb("usbc release")
    return response
end

function _ARM_.powerCycle(sequence)
    local res1 = _ARM_.sendCommand({param1 = "gpio_set (1,PG15=1)"})
    time_utils.delay(100)
    local res2 = _ARM_.sendCommand({param1 = "gpio_set (1,PG15=0)"})
    local buff = ""
    while true do
        local str = tostring(armObj:readString())
        print("powerCycle buff : " .. str)
        buff = buff .. str
        if string.find(buff, "build_time%s:%d+:%d+:%d+\r\n") then
            break
        end
        time_utils.delay(100)
    end
    if res1 and res2 then
        return true
    else
        return false
    end
end

local function getMACAddr()
    -- for macOS to get mac addr
    -- local f = io.popen("ifconfig en0 ether")
    -- local matchFormat = "ether (%x*:%x*:%x*:%x*:%x*:%x*)"
    -- for Windows to get mac addr
    local f = io.popen("getmac")
    local matchFormat = "(%x*%-%x*%-%x*%-%x*%-%x*%-%x*)"
    if not f then
        return "00:00:00:00:00:00"
    end
    local ifconfgLog = f:read("*a")
    f:close()
    f = nil
    if ifconfgLog then
        return string.match(ifconfgLog, matchFormat)
    else
        return "00:00:00:00:00:00"
    end
end

local macAddr = getMACAddr()
local function createNewSN()
    local macAddrModify = string.format("%02X", args.id) .. macAddr:sub(3, 17)
    uuid.seed()
    local id = string.upper(string.gsub(uuid(macAddrModify), "%-", ""))
    local snData = snHeader .. id
    local checkSum = 0
    for i = 0, 19 do
        local char = snData:sub(2 * i + 1, 2 * i + 2)
        checkSum = checkSum + tonumber(char, 16)
    end

    return snHeader .. id .. string.format("%08X", checkSum)
end

function _ARM_.readResetInfo(sequence)
    local starttime = time_utils.get_unix_time_ms();
    while true do
        local response = armObj:readString();
        if string.find(response, "softeare version") then
            return string.gsub(string.match(response, "softeare version:(.*)build"), "[\r\n]", "")
        end
        if time_utils.get_time_delta_ms(starttime) >= 4000 then
            return "--FAIL--Read Reset Info Timeout";
        end
    end
end

function _ARM_.getDUTSN(sequence)
    local rsp = _ARM_.sendCommand({param1 = "UART 6,\"sn_read\""})
    if rsp and #rsp == 48 and rsp:sub(1, 8) == snHeader then
        return rsp
    else
        local newSN = createNewSN()
        local isOK = _ARM_.sendCommand({param1 = "UART 6,\"sn_write " .. newSN .. "\""})
        if isOK == "--PASS--" then
            rsp = _ARM_.sendCommand({param1 = "UART 6,\"sn_read\""})
            if rsp and #rsp == 48 and rsp:sub(1, 8) == snHeader then
                return rsp
            else
                return "--FAIL--Read SN Fail"
            end
        else
            return "--FAIL--Write SN Fail"
        end
        return "--FAIL--Read SN Fail"
    end
end

function _ARM_.getChipID(sequence)
    local rsp = _ARM_.sendCommand({param1 = "UART 6,\"chip_id\""})
    rsp = string.gsub(rsp, "%,", "")
    return rsp
end

function _ARM_.detectStatus(sequence)
    time_utils.delay(1000)
    local io_level = _ARM_.sendCommand({param1 = "gpio_get (1,PB4)"})
    if io_level then
        return tonumber(io_level)
    end

    return -999
    -- if io_level == 0 then
    --     return "OK"
    -- else
    --     return "UOP"
    -- end
end

local function SetState(t)
    local count = #t.IO
    local cmd = "IO SET(" .. count
    local b, s = 1, 2
    for i = 1, count do
        local bit = "bit" .. t.IO[i][b]
        local state = t.IO[i][s]
        cmd = cmd .. "," .. bit .. "=" .. state
    end
    cmd = cmd .. ")"

    return cmd
end

local function ReadState(t)
    local count = #t.IO
    local cmd = "IO READ(" .. count
    local b, s = 1, 2
    for i = 1, count do
        local bit = "bit" .. t.IO[i][b]
        local state = t.IO[i][s]
        cmd = cmd .. "," .. bit
    end
    cmd = cmd .. ")"

    return cmd
end

function _ARM_.SetIO(sequence)

    local model = tostring(sequence and sequence.param1)
    local status = tostring(sequence.param2)
    print("model", model)
    print("status",status)

    local timeout = sequence.timeout or 2000

    local relay_config = HWIO.RelayTable[model]
    print("relay_config",relay_config)
    if not relay_config then
        error(string.format("Model '%s' not found in RelayTable", model))
    end

    local io_config = relay_config[status]
    print("io_config", io_config)
    if not io_config then
        io_config = relay_config
    end
    local cmd = SetState(io_config)
    print("cmd", cmd)
    local response = armObj:sendReceive(cmd, timeout)

    if string.match(response,"OK") then
        return true
    else
        return false
    end
end

function _ARM_.measAdcVol(sequence)
    -- MeasVolt INT_ADC_1: 3298 MV 
    -- (^_^)
    local type = sequence and sequence.param1
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = "ADC READ"
    local response = armObj:sendReceive(cmd, timeout) or ""
    print("response is ##",response)
    local val = string.match(response,"volt%s*=%s*(%d+%.%d+)")
    if type == "typec" then
        val = val*6.9/2.2
    end
    if not val then
        return "--FAIL--No Value"
    end
    -- local val_str = tonumber(string.format("%.2f",val))
    local val_str = math.floor(val)
    return val_str
end

function _ARM_.measAdcCurr(sequence)
    local type = sequence and sequence.param1
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = "ADC READ"
    local val = 0
    -- for i = 1,100 do        
        local response = armObj:sendReceive(cmd, timeout) or ""
        print("response is ##",response)
        -- local val,unit = string.match(response,":%s*([%d%.%+%-]+)%s*([%w]+)")
        val = string.match(response,"volt%s*=%s*(%d+%.%d+)")
        if type == "typec" then
            val = (val-2498) / 10 / 0.05 
            print("val:", val)
        end
        -- if val > 450 then
        --     break
        -- end
        time_utils.delay(10)
    -- end
    -- print("val:", val)
    if not val then
        return "--FAIL--No Value"
    end
    local curr_str = math.floor(val)
    return curr_str
end

function _ARM_.getVal_Curr(sequence)
    local type = sequence and sequence.param1
    local value = ""
    if type == "curr" then
        return valTable["curr"]
    else
        return valTable["volt"]
    end
    return false
end

function _ARM_.measVolCurr(sequence)
    local cmd = "CPS4520 MEA"
    local volt = 0
    local curr = 0
    for i=1,15 do
        local response = armObj:sendReceive(cmd, 3000) or ""
        print("response is ##",response)
        if string.find(response,"err") then
            print("error occur in meas")
        else
            curr = string.match(response,"vcurr%s*=%s*(%d+)")
            print("curr is ##",curr)
            volt = string.match(response,"volt%s*=%s*(%d+)")
            print("@@VAL IS",volt)
            if tonumber(volt) > 4750 and tonumber(curr) > 295 then
                break
            end
        end
        time_utils.delay(500)
    end
    valTable["volt"] = volt
    valTable["curr"] = curr
    print("#$#$#$#$"..valTable["volt"]..";"..valTable["curr"])
    return true
end



function _ARM_.checkId(sequence)
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = "CPS4520 ID"
    local response = ""
    local id = ""
    for i = 1,12 do
        response = armObj:sendReceive(cmd, timeout) or ""
        print("response is ##",response)
        -- local id = string.match(response,"cps4520%s*=%s*(%d+%s%d+)")
        id = response:gsub("%D","")
        print("curr is ##",id)
        if not string.find(response,"err") then
            break
        end
        time_utils.delay(500)
    end
    if string.find("452045204520",id) then
        return true
    else
        return false
    end
end
-- function _ARM_.SetIO(sequence)
--     local model = sequence and sequence.param1
--     local status = sequence.param2
--     local hwio_table = HWIO["RelayTable_"..string.upper(stationStage)][model]
--     print("hwio_table",hwio_table)
--     if hwio_table == nil then
--         assert(false, "--**Error**--CAL: [" .. tostring(model) .. "] not in the Relay_Table list.")
--         return true
--     end
--     local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
--     local cmd = SetState(hwio_table[status])
--     local response = armObj:sendReceive(cmd, timeout)
--     if string.match(response,"OK") then
--         return true
--     else
--         return false
--     end
--     -- return tostring(response)
-- end

function _ARM_.ReadIO(sequence)
    local model = sequence and sequence.param1
    local hwio_table = HWIO["RelayTable_"..stationStage][model]
    if hwio_table == nil then
        assert(false, "--**Error**--CAL: [" .. tostring(model) .. "] not in the Relay_Table list.")
        return true
    end
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local cmd = ReadState(hwio_table["CONNECT"])
    local response = armObj:sendReceive(cmd, timeout);
    if string.find(response,"OK") then
        response = string.match(response,"(.-)[\r\n]*OK")
        return "--PASS--"..string.gsub(response,"[\r\n]+",",")
    else
        return false
    end
end

function _ARM_.ResetIO(sequence)
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local response = armObj:sendReceive("RESET ALL IO", timeout);
    if string.match(response,"OK") then
        return true
    else
        return false
    end
end

function _ARM_.relay(sequence)
    return true
end

function _ARM_.sendOnly(sequence)
    local cmd = string.gsub(tostring(sequence.param1), "*", ",")
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    return armObj:writeString(cmd)
end

function _ARM_.parse(sequence)
    return parse_module.getValueByKey(DeviceName, sequence.param1, sequence.unit)
end

function _ARM_.getSetIOCmd(sequence)
    local station = sequence.param1
    local ioName = common.split(sequence.param2, " ")[1]
    local status = common.split(sequence.param2, " ")[2]
    print("station===>", station)
    print("ioName===>", ioName)
    print("status===>", status)
    local hwio_table = HWIO["RelayTable_"..station][ioName]
    return SetState(hwio_table[status])
end

function _ARM_.sendRecieve(sequence)
    local cmd = sequence.param1
    local timeout = sequence.param2 and tonumber(sequence.param2) or 5000
    local response = armObj:sendReceive(cmd, timeout)
    return response
end

function _ARM_.setIOMap2TM()
    
end

function _ARM_.getTemp(sequence)
    local cmd = "TMP117 GET TMP"
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local response = armObj:sendReceive(cmd, timeout) or ""
    local temp = string.match(response,"Temp value: (.-)\r\n")
    if not temp then
        return "--FAIL--No temp"
    end
    return temp
end



print("< ARMCore > Load instrument.ARMCore.lua Success")
return _ARM_
