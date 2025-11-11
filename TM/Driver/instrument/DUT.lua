print("< DUT > Load instrument.DUT.lua....")
local DUT = {}
local MCUDeviceName = "MCU_DEVICE" .. args.id
local BLEDeviceName = "BLE_DEVICE" .. args.id
-- local ZmqDevice = require("console.ZmqDevice")
-- local MCUObj = ZmqDevice:new(MCUDeviceName, "serial")
local BLEObj = require("instrument.RF52832"):new("RF52832_deviceName")
local time_utils = require("utils.time_utils")
local common = require("utils.common")
local TMSync = require("TestContext.TMSync")
local TMPlugin = require("TestContext.TMPlugin")
-- local smuComm = require("instrument.smuComm")
local tc = require("TestContext.TestContext")
local json = require "dkjson"
DUT.resultTab = {}
DUT.BLE_SN = ""
DUT.PCB_SN = ""
DUT.BLE_ADDR = ""
DUT.bleMacAddr = ""
DUT.fixID = ""
DUT.UnlockPW = ""
DUT.SNIFTURE = false
DUT.RSSI = ""
local stationStage = tc:GetStationStage();

local cmd_list = {
    get_msp_serial      = {0x11},
    get_battery_state   = {0x12},
    get_amplitude       = {0x02},
    unlock              = {0x96,0xD9,0x55,0x39,0x08,0x8C,0xE8,0x58,0x55},
    increase            = {0xA1},
    decrease            = {0xA2},
    get_treatment_mode  = {0x01},
    treatment_on        = {0x81,0x00,0x01},
    treatment_off       = {0x81,0x00,0x00},
    get_sys_time        = {0x0A},
    set_sys_time        = {0x8A},
    get_msp_version     = {0x10},
    ship_mode           = {0x9C,0x0A,0x69},
}

local cmd_list_m3 = {
    unlock              = {0x08,0x01,0x12,0x08},
    treatment_on_100        = {0x08,0x02,0x1a,0x0E,0x0A,0x08},
    treatment_off_100       = {0x08,0x03,0x1a,0x0E,0x0A,0x08},
    treatment_on_200        = {0x08,0x02,0x1a,0x0F,0x0A,0x08},
    treatment_off_200       = {0x08,0x03,0x1a,0x0F,0x0A,0x08},
    Pause_treatment     = {0x08,0x04,0x1a,0x0E,0x0A,0x08},
    Resume_treatment    = {0x08,0x05,0x1a,0x0E,0x0A,0x08},
    Increment_intensity = {0x08,0x06,0x1a,0x0E,0x0A,0x08},
    Decrement_intensity = {0x08,0x07,0x1a,0x0E,0x0A,0x08},
}

local treatment_type = {
    probing = {0x10,0x01,0x18},
    default = {0x10,0x02,0x18},
}

local TREATMENT_METADATA = {0x00,0x11,0x22,0x33,0x44,0x55,0x66,0x77}

local treatmentStatus = {
    off = "0xc10x000x00",
    on = "0xc10x000x04",
    ramping = "0xc10x000x03",
    probing = "0xc10x000x08",
}
-- function DUT.openMCU(port, setting)
--     print("====================================================>>>")
--     print("       Opening MCU serial port            ");
--     print("MCU Device Name: ", MCUObj.deviceName);
--     MCUObj:setDetectString("$ZTM>\r\n");
--     MCUObj:setTerminalString("")
--     MCUObj:openLogFile("C:\\vault\\Intelli_log\\uart_log\\mcu.txt")
--     MCUObj:setSerialPort(setting or "460800,n,8,1")
--     if MCUObj:open(port) then
--         print("       Opening MCU serial port successful           ");
--         return true;
--     else
--         print("       Opening MCU serial port fail           ");
--         return false;
--     end
-- end

-- function DUT.closeMCU()
--     print("====================================================>>>")
--     print("       Close MCU serial port         ")
--     print("MCU Device Name is: ", MCUObj.deviceName);
--     MCUObj:close();
--     MCUObj:delete();
--     print("       Close MCU serial port complete      ")
--     print("<<<====================================================")
--     return true;
-- end

local function parseMcuResponse(result)
    DUT.resultTab = nil
    DUT.resultTab = {}
    for key,vaule in (string.gmatch(tostring(result),"\"(%a+)\":%s+\"(.-)\"")) do
        DUT.resultTab[key] = vaule
    end
    for key,vaule in (string.gmatch(tostring(result),"\"(%a+)\":%s+(%d+)")) do
        DUT.resultTab[key] = vaule
    end

    -- local ret = string.match(result, "%$ZTM%+{\"test\":%s+\"(.+)\"}")
    return ret
end

-- function DUT.sendCmd2MCU(sequence)
--     local cmd = tostring(sequence.param1)
--     local key = sequence.param2
--     local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
--     local response = MCUObj:sendReceive(cmd, timeout);
--     parseMcuResponse(response)
--     if not key then
--         return DUT.resultTab["test"] ~= nil
--     else
--         return DUT.resultTab[key]
--     end
-- end

-- function DUT.sendOnly2MCU(sequence)
--     local cmd = tostring(sequence.param1)
--     local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
--     return MCUObj:writeString(cmd)
-- end

function DUT.sendCmd2BLE_M3(sequence)
    local cmdType = tostring(sequence.param1):lower()
    local intensity = sequence and sequence.param2 or ""
    local cmd = ""

    if cmdType == "unlock" then
        cmd = "1 "..DUT.UnlockPW
    elseif cmdType == "treatment_on" then
        cmd = "2 d 2 "..intensity
    elseif cmdType == "treatment_off" then
        cmd = "3"
    elseif cmdType == "set_serial" then
        if DUT.SNIFTURE then
            print("scan_sn = read_sn")
            return true
        else
            cmd = "12 ".. DUT.BLE_SN
        end
    elseif cmdType == "TBD" or cmdType == "TBC" then
        return true
    end
    if intensity == "debug" then
        cmd = sequence.param1
    end
    local HexCmd = TMSync.getEnsoM3BLECommand(cmd)
    -- print("HexCmd:",HexCmd)
    local response = BLEObj:sendCommandByteReceive_M3(HexCmd,4)
    -- print("BLEResponse:",response)
    print("M3recv===>",tostring(TMSync.getEnsoM3BLEResutl(response)):lower())
    if response ~= "" and string.find(tostring(TMSync.getEnsoM3BLEResutl(response)):lower(),"success") then
        return true
    end

    return false

    -- local cmd = tostring(sequence.param1):lower()
    -- local option = sequence and sequence.param2 or ""
    -- local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    -- local response = ""
  
    -- if cmd == "unlock" then
    --     response = BLEObj:sendCommandByteReceive_M3(cmd_list_m3[cmd],DUT.UnlockPW,4)
    --     return response:gsub("%s","") == "0x080x010x100x01"
    -- elseif cmd == "treatment_off_default" then
    --     local intensity = string.format("%02x", option)
    --     if option == "200" then
    --         intensity = intensity.."01"
    --     end
    --     local combined_table = {}
    --     for _, v in ipairs(cmd_list_m3["treatment_off_"..option]) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(TREATMENT_METADATA) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(treatment_type["default"]) do
    --         table.insert(combined_table, v)
    --     end
    --     response = BLEObj:sendCommandByteReceive_M3(combined_table,intensity,4)
    --     return response:gsub("%s","") == "0x080x030x100x01"
    --  elseif cmd == "treatment_off_probing" then
    --     local intensity = string.format("%02x", option)
    --     if option == "200" then
    --         intensity = intensity.."01"
    --     end
    --     local combined_table = {}
    --     for _, v in ipairs(cmd_list_m3["treatment_off_"..option]) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(TREATMENT_METADATA) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(treatment_type["probing"]) do
    --         table.insert(combined_table, v)
    --     end
    --     response = BLEObj:sendCommandByteReceive_M3(combined_table,intensity,4)
    --     return response:gsub("%s","") == "0x080x030x100x01"
    -- elseif cmd == "treatment_on_default" then
    --     local intensity = string.format("%02x", option)
    --     if option == "200" then
    --         intensity = intensity.."01"
    --     end
    --     local combined_table = {}
    --     for _, v in ipairs(cmd_list_m3["treatment_on_"..option]) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(TREATMENT_METADATA) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(treatment_type["default"]) do
    --         table.insert(combined_table, v)
    --     end
    --     response = BLEObj:sendCommandByteReceive_M3(combined_table,intensity,4)
    --     return response:gsub("%s","") == "0x080x020x100x01"
    -- elseif cmd == "treatment_on_probing" then
    --     local intensity = string.format("%02x", option)
    --     if option == "200" then
    --         intensity = intensity.."01"
    --     end
    --     local combined_table = {}
    --     for _, v in ipairs(cmd_list_m3["treatment_on_"..option]) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(TREATMENT_METADATA) do
    --         table.insert(combined_table, v)
    --     end
    --     for _, v in ipairs(treatment_type) do
    --         table.insert(combined_table, v)
    --     end
    --      for _, v in ipairs(treatment_type["probing"]) do
    --         table.insert(combined_table, v)
    --     end
    --     response = BLEObj:sendCommandByteReceive_M3(combined_table,intensity,4)
    --     return response:gsub("%s","") == "0x080x020x100x01"
    -- elseif cmd == "get_msp_version" then
    --     response = (response:gsub("%s","")):sub(13,24)
    --     -- for i=1,3 do
    --     --     if #response < 12 then
    --     --         print("get_msp_version retry")
    --     --         response = BLEObj:sendCommandByteReceive(cmd_list[cmd], 1);
    --     --         response = (response:gsub("%s","")):sub(13,24)
    --     --     else
    --     --         break
    --     --     end 
    --     -- end
    --     if #response < 12 then
    --         return false
    --     end
    --     local item = ""
    --     local ret = ""
    --     for i=1,12,4 do
    --         item = tonumber(response:sub(i,i+3))
    --         ret = ret .. item .. "."
    --     end
    --     return ret:sub(1,-2)
    -- elseif cmd == "get_msp_version" then
    --     return "TBD"
    -- elseif cmd == "TBD" then
    --     return "TBD"
    -- else
    --     return response
    -- end
end

function DUT.sendCmd2BLE(sequence)
    local cmd = tostring(sequence.param1):lower()
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    local response = BLEObj:sendCommandByteReceive(cmd_list[cmd], 1);
    -- local ret = parse_module.parseResponse(DeviceName, cmd, response, sequence.unit)
    -- print("MCU parse ret", ret)
    if cmd == "unlock" then
        for i=1,5 do
            if response:gsub("%s","") == "0xd60x000x00" then
                return true
            end
            response = BLEObj:sendCommandByteReceive(cmd_list[cmd], 1);
        end
        return "--FAIL--"
    elseif cmd == "get_treatment_mode" then
        response = response:gsub("%s","")
        for k,v in pairs(treatmentStatus) do
            if string.find(response,v) then
                return k
            end
        end
    elseif cmd == "treatment_off" or cmd == "treatment_on" then
        return response:gsub("%s","") ~= "0xd70x10"
    elseif cmd == "get_battery_state" then -- 0xd2 0x00 0x46 
        if not string.find(tostring(response), "0xd2") then
            return false
        end
        response = response:gsub("%s","")
        return tonumber(string.sub(response,5,8))*255 + tonumber(string.sub(response,9,12))
    elseif cmd == "get_msp_version" then
        response = (response:gsub("%s","")):sub(13,24)
        -- for i=1,3 do
        --     if #response < 12 then
        --         print("get_msp_version retry")
        --         response = BLEObj:sendCommandByteReceive(cmd_list[cmd], 1);
        --         response = (response:gsub("%s","")):sub(13,24)
        --     else
        --         break
        --     end 
        -- end
        if #response < 12 then
            return false
        end
        local item = ""
        local ret = ""
        for i=1,12,4 do
            item = tonumber(response:sub(i,i+3))
            ret = ret .. item .. "."
        end
        return ret:sub(1,-2)
    elseif cmd == "TBD" then
        return "TBD"
    else
        return response
    end
end

function DUT.sendOnly2BLE(sequence)
    local cmd = tostring(sequence.param1)
    local type = sequence and sequence.param2
    local timeout = (sequence and sequence.timeout and tonumber(sequence.timeout)) or 2000;
    if type == "string" then
        return BLEObj:writeString(cmd)
    else
        return BLEObj:sendCommandByte(cmd_list[cmd])
    end
end

function DUT.measureShippingCurr(sequence)
    local startTime = time_utils.get_unix_time_ms()
    -- while tonumber(time_utils.get_unix_time_ms()) - startTime < 10000 do
    --     local ret = smuComm.MeasureI(sequence)  --rangei, nplc
    --     if ret < 1 then
    --         return ret
    --     end
    --     time_utils.delay(50)
    -- end
    local ret
    while tonumber(time_utils.get_unix_time_ms()) - startTime < 10000 do
        sequence.param1 = 0.00001
        -- for i=1,3 do
        ret = smuComm.MeasureI(sequence)  --rangei, nplc
        if ret < 1 then
            return ret
        end
        time_utils.delay(50)
        -- end
        ------------retry start--------------
        print("send ship_mode again");
        DUT.sendOnly2BLE({param1="ship_mode",timeout=5000})
        time_utils.delay(5000)
        ret = smuComm.MeasureI(sequence)  --rangei, nplc
        if ret < 1 then
            return ret
        end
        time_utils.delay(50)

        print("measureShippingCurr change large range");
        for i=1,3 do
            sequence.param1 = 0.1    -- change large range to measure
            ret = smuComm.MeasureI(sequence)  
            if ret < 1 then     -- if ret < 1, then change small range to measure a exact value
                sequence.param1 = 0.00001
                local ret1 = smuComm.MeasureI(sequence)  --rangei, nplc
                if ret1 < 1 then
                    return ret1
                end
                return ret
            end
            time_utils.delay(50)
        end
        ------------retry finish--------------
    end
    return ret
end

function DUT.readOnly2BLE(sequence)
    -- local startTime = time_utils.get_unix_time_ms()
    BLEObj:setDetectLength(9)
    time_utils.delay(20)
    -- while (time_utils.get_time_delta_ms(startTime) < 20000)  do
    BLEObj:waitForLength(5000)
    local ret = BLEObj:readHexString()
    ret = ret:gsub("%s","")

    print("== Read from DUT:",ret)
    for k,v in pairs(treatmentStatus) do
        if string.find(ret,v) then
            return k
        end
    end
    -- end
    return ret
end
function DUT.loopBackTest(sequence)
    local cmd = sequence and sequence.param1
    DUT.sendCmd2MCU({param1="a"}) -- clear buffer data
    BLEObj:setDetectLength(#cmd)
    BLEObj:clearBuffer();
    BLEObj:writeString(cmd);
    DUT.sendCmd2MCU({param1="b"}) -- send buffer data
    BLEObj:waitForLength(5000)
    -- for i=1,5 do
    --     local ret = BLEObj:readString(cmd);
    --     print("loopBackTest:",i,ret)
    --     if ret ~= "" then 
    --         return string.find(ret,cmd)
    --     end
    -- end
    return string.find(BLEObj:readString(),cmd)
end

function DUT.setTreatment(sequence)
    local amp = sequence and sequence.param1 or "100"
    local cmd = sequence and sequence.param2 or "increase"
    local expRet = "" 
    if amp == "100" then
        expRet = "0xc20x020xa7"
    elseif amp == "50" then
        expRet = "0xc20x010x53"
    end
    local startTime = time_utils.get_unix_time_ms()
    while true do
        if time_utils.get_time_delta_ms(startTime) >= ((sequence and sequence.timeout) - 1000)  then
            return "--FAIL--Timeout"
        end
        local ret = BLEObj:sendCommandByteReceive(cmd_list[cmd], 1);
        print("Treatment adc value:",ret)
        if ret:gsub("%s","") == expRet then
            return true
        elseif ret:gsub("%s","") == "0xd70x10" then
            return "--FAIL--UNLOCK"
        end
    end
    return false
end

function DUT.setDeviceTime(sequence)
    local sysTime = os.time()
    local cmdTab = {0x8A}
    sysTime = string.format("%x",sysTime)
    print("##### sysTime:",sysTime)
    for i=1,8,2 do
        local item = tonumber("0x"..sysTime:sub(i,i+1))
        cmdTab[#cmdTab+1] = item
    end
    cmd_list["set_sys_time"] = cmdTab
    -- DUT.sendOnly2BLE({param1="set_sys_time"})
    return os.date("%Y-%m-%d_%H-%M-%S","0x"..sysTime)
end

function DUT.getDeviceTime(sequence)
    -- local ret = DUT.sendCmd2BLE({param1="get_sys_time"})
    -- ret = ret:gsub("%s","")
    -- print("#### getDeviceTime return:",ret)
    -- local deviceTime = string.match(ret,"0xca(.*)")
    -- if deviceTime then
    --     deviceTime = tonumber(deviceTime:gsub("0x",""))
    --     return os.date("%Y-%m-%d_%H-%M-%S",deviceTime)
    -- else
    --     return false
    -- end
end

function DUT.scanDevicesWithTimeoutML(sequence)
    local timeout = sequence and sequence.param1 or 10
    local scanList = BLEObj:scanDevicesWithTimeout(timeout)
    if #scanList > 0 then
        return true
    end
    return false
end

function DUT.connectDUTbyBLE(sequence)
    if BLEObj:isOpen() then
        BLEObj:atInit()
        BLEObj:entryATCmdMode()
        BLEObj:clearBuffer()
        BLEObj:scanDevicesWithTimeout(10)
        local ret = BLEObj:connectDeviceRSSI(DUT.BLE_SN:sub(4,-1))
        BLEObj:exitATCmdMode()
        if ret ~= "done" then
            print("=======BLE CONNECT FAIL======")
            BLEObj:clearBuffer()
            -- BLEObj:restart()
            -- BLEObj:clearBuffer()
            BLEObj:scanDevicesWithTimeout(10)
            ret = BLEObj:connectDeviceRSSI(DUT.BLE_SN:sub(4,-1))
            if ret ~= "done" then
                print("=======BLE CONNECT1 FAIL======")
                return false
            end
        end
        return true
    else
        return false
    end
    return false
end

function DUT.checkBLE(sequence)
    BLEObj:entryATCmdMode()
    local type = string.lower(tostring(sequence.param1))
    local uuid = sequence.param2 or ""
    local ret = ""
    if type == "readcharge" then
        print("<<<<<<<<charge:")
    elseif type == "readdevtime" then
        print("<<<<<<<<devtime:")
    elseif type == "readble" then
        print("<<<<<<<<ble:")
    elseif type == "readfirmware" then
        print("<<<<<<<<firmware:")
    elseif type == "readsn" then
        print("<<<<<<<<SN:")
    end

    ret = BLEObj:getBLEinfo(type, uuid)
    BLEObj:exitATCmdMode()
    
    if type == "readsn" then
        DUT.SNIFTURE = false
        if ret then 
            if ret == DUT.BLE_SN then
                DUT.SNIFTURE = true
                print("The SN that be read :",ret)
                return true
            else
                print("--FAIL-- read_sn ≠ scan_sn")
                return true
            end
        else
            print("NO SN")
            ret = "NO SN"
        end
    end

    if type == "readble" and TMSync.GetPostResultStatus() and stationStage == "FG" then
        DUT.saveVariableIgnoreNonSetting_Json({param1="FW_VERSION",param2=ret})
    end
    
    return ret
end

function DUT.connectBLEByMac(sequence)
    local macAddr = sequence and sequence.param1 or DUT.bleMacAddr
    if BLEObj:isOpen() then
        -- BLEObj:atInit()
        -- BLEObj:entryATCmdMode()
        -- BLEObj:clearBuffer()
        -- BLEObj:scanDevicesWithTimeout(5)" 
        -- DUT.bleMacAddr = "FB:55:EE:C3:58:C8"
        -- DUT.BLE_SN = "E3DProto2000D4"
        local ret = BLEObj:connectDevice(false, macAddr, DUT.BLE_SN:sub(4,-1), 6000)
        BLEObj:exitATCmdMode()
        return ret == "done"
    else
        return false
    end
    return false
end

function DUT.scanDUTbyBLE(sequence)
    local level = ""
    DUT.BLE_ADDR = ""
    local levellimit = tonumber(sequence.param2) or -999
    for i=1,10 do
        print("scan dut times:",i)
        if BLEObj:isOpen() then
            BLEObj:atInit()
            BLEObj:entryATCmdMode()
            BLEObj:clearBuffer()
            local deviceList = BLEObj:scanDevicesWithTimeout(10)
            if #deviceList == 0 then
                return "--FAIL-- No Devices"
            end
            level = BLEObj:getLevelBy("handle",deviceList[1]["handle"]) or false
            DUT.BLE_ADDR = BLEObj:getMacAddr("handle",deviceList[1]["handle"]) or false
            -- BLEObj:exitATCmdMode()
        end

        if (sequence.param1 == "" or sequence.param1 == nil or DUT.BLE_ADDR == tostring(sequence.param1)) and level >= levellimit then
            break
        end
        time_utils.delay(500)
    end
   
    return level
end

function DUT.getDUTRSSIbyObserverMode(sequence)
    local macAddr = sequence.param1
    DUT.BLE_ADDR = macAddr
    print(sequence.param2)
    local keyWord,RSSIlimit,hexString,timeout = string.match(sequence.param2,"(.-);(.-);(.-);(.-);")
    print("RSSIlimit"..RSSIlimit)
    local RSSI = nil
    if BLEObj:isOpen() then
        BLEObj:atInit()
        BLEObj:entryATCmdMode()
        BLEObj:clearBuffer()
        if timeout == nil or timeout == "" then
            timeout = 5
        end
        RSSI = BLEObj:scanDevicesByObserver(macAddr,keyWord,RSSIlimit,hexString,timeout)
    end
    if RSSI then
        DUT.RSSI = tonumber(RSSI)
        return true
    end
    return "--FAIL-- got nil from observer."
end

function DUT.scanBLEMacAddr(sequence)
    return DUT.BLE_ADDR
end

function DUT.disconnectDUTbyBLE(sequence)
    if BLEObj:isOpen() then
        --BLEObj:disconnectDevice()
        return BLEObj:disconnectAll() == "done"
    else
        return true
    end
    return false
end

function DUT.getPowerLevel(sequence)
    -- if DUT.RSSI then
    --     return DUT.RSSI
    -- end
    local key = sequence and sequence.param1 or "handle"
    local value = sequence and sequence.param2
    local level = false
    if key == "macAddr" then
        level = BLEObj:getLevelBy(key, DUT.bleMacAddr) or false
    elseif key ==  "handle" then
        level = BLEObj:getLevelBy("handle",BLEObj.scanDeviceList[1].handle) or false
    else
        level = BLEObj:getLevelBy(key,value) or false
    end
    return level
end

function DUT.GetBLESn(sequence)
    -- if DUT.BLE_SN == "" then
    DUT.BLE_SN = (TMSync.GetDutSn({param1="SN1"})):gsub("%s","")
    -- end
    return DUT.BLE_SN
end

function DUT.GetPCBSn(sequence)
    if DUT.PCB_SN == "" then
        DUT.PCB_SN = (TMSync.GetDutSn({param1="SN2"})):gsub("%s","")
    end
    return DUT.PCB_SN
end

function DUT.GetFixID(sequence)
    -- DUT.fixID = "CYGPCBA24D001"
    -- if DUT.fixID == "" then
    --     DUT.fixID = TMSync.getFixID()
    -- end
    DUT.fixID = TMSync.getFixID()
    print("=====DUT.fixID",DUT.fixID)
    return DUT.fixID
end


function DUT.getUserAuthority(sequence)
    local uutinfo = tc:GetUUTInfo()
    return uutinfo.TestMode
    -- local ret = string.match(TMSync.getUserAuthority(),"(%w+)") 
    -- return ret
end


function DUT.updateUnlockCmd(cmd)
    cmd_list["unlock"] = cmd
end

function DUT.waitDutCharge(sequence)
    local powerTarget = sequence.param1
    local timeout = 180000
    local power = 0
    local startTime = time_utils.get_unix_time_ms()
    while true do
        local nowTime = time_utils.get_unix_time_ms()
        if tonumber(nowTime) - tonumber(startTime) > timeout then
            break
        end
        power = tonumber(DUT.sendCmd2BLE({param1 = "get_battery_state"}))
        if power and power >= tonumber(powerTarget) then
            break
        end
        time_utils.delay(100)
    end
    return power
end

function DUT.waitDutChargeM3(sequence)
    local currentPower = tonumber(sequence.param1)
    local targetPower = tonumber(sequence.param2)
    local timeout = 15 * 60
    local DUTSleepTime = 3 * 60
    local devTimeCycle = 256
    local testCycle = 0
    local result = true
    local upLimitPower = 85
    if currentPower <= upLimitPower then
        return true
    end
    if currentPower > targetPower then
        if not DUT.sendCmd2BLE_M3({param1="unlock"}) then
            print("unlock fail")
            return false
        end
        local lastReadTime = 9999
        while true do
            local nowTime = tonumber(DUT.checkBLE({param1= "readdevtime"}))
            if lastReadTime > nowTime then
                testCycle = testCycle + 1
                DUT.sendCmd2BLE_M3({param1="treatment_off",param2="100"})
                time_utils.delay(500)
                DUT.sendCmd2BLE_M3({param1="treatment_on",param2="100"})
            end
            currentPower = tonumber(DUT.checkBLE({param1="readcharge"}))
            print("currentPower===>", currentPower)
            if currentPower <= targetPower then
                result = currentPower
                break
            end
            if (testCycle-1) * devTimeCycle > timeout then
                print("waitDutChargeM3 timeout")
                result = "--FAIL--"..tostring(currentPower)
                break
            end
            time_utils.delay(5000)
            lastReadTime = nowTime
        end
        DUT.sendCmd2BLE_M3({param1="treatment_off",param2="100"})
    end
    return result
end

function DUT.saveBigVariables_Json(item,value)
    for i=1,5 do
        local ret = TMSync.saveBigVariables_Json(item,value)
        print("saveVariableIgnoreNonSetting_Json:",ret)
        if ret and string.find(ret,'PASS') then
            return ret
        end
        time_utils.delay(100)
    end

    return false    
end

function DUT.saveVariableIgnoreNonSetting_Json(sequence)
    for i=1,5 do
        local ret = TMSync.saveVariableIgnoreNonSetting_Json(sequence.param1,sequence.param2)
        print("saveVariableIgnoreNonSetting_Json:",ret)
        if ret and string.find(ret,'PASS') then
            return ret
        end
        time_utils.delay(100)
    end
    
    return false    
end

function DUT.getVariablesCheck_Json(station)
    local ret = TMSync.getVariablesCheck_Json(station)
    print("getVariablesCheck_Json:",ret)
    if string.find(ret,"FAIL") then
        -- TMPlugin.ShowErrorMsgBox(-333, "Slot" .. args.id .. " Get variable Fail: " .. ret)
        return nil
    end
    local lua_table, pos, err = json.decode(ret, 1, nil)

    return lua_table

end

function DUT.checkMBSno(sequence)
    local ret = TMSync.checkMBSno()
    print("CheckMBSno:",ret)
    return ret
end

function DUT.getBoardsSN(sequence)
    local ret = TMSync.getBoardsSN()
    print("getBoardsSN:",ret)
    return ret
end

function DUT.waitForAction(sequence)
    local msg = sequence and sequence.param1
    local timeout = sequence and tonumber(sequence.param2)
    local title = 'NOTE'
    local ret = TMSync.autoCloseMessageBox(msg,title,timeout)
    if string.find(ret,"Yes") then
        return true
    end
    return false
end

print("< DUT > Load instrument.DUT.lua Success")


function DUT.OTA(sequence)
    local firmware =  sequence and sequence.param1
    DUT.connectBLEByMac()
    -- BLEObj:entryATCmdMode()
    local currentRev = DUT.checkBLE({["param1"]="readble"})
    if string.find(firmware,currentRev) then
        return currentRev
    end
    BLEObj:entryATCmdMode()
    if DUT.bleMacAddr then
        local ota_result = BLEObj:OTA(DUT.bleMacAddr,firmware,BLEObj)
    else
        print("MacAddr got nil")
    end
    DUT.connectBLEByMac()
    -- BLEObj:entryATCmdMode()
    currentRev = DUT.checkBLE({["param1"]="readble"})
    return currentRev
end

return DUT
