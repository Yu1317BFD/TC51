print("< TC51 > Load instrument.TC51.lua....")
local TC51 = {}
local BLEObj = require("instrument.RF52832"):new("RF52832_deviceName")
local vsObj = require("instrument.VSCreator"):new("VSCreator_deviceName")
local IT6720Obj = require("instrument.IT6720"):new("IT6720_deviceName")
local time_utils = require("utils.time_utils")
local common = require("utils.common")
local DUT = require("instrument.DUT")
local CommInterface = require("console.CommInterface")
local OTA = require("instrument.OTA")
TC51.bleMacAddr = ""
TC51.BLE_SN = ""
TC51.SN = ""
TC51.TIME = ""


local namedCmds = {
    getcurrentstatus                = "0xAA 0x42 0xDA 0x01 0x00 0x00 0x33",
    testmode                        = "0xAA 0x02 0xCF 0x01 0x00 0x01 0x01 0x66",
    exittestmoede                   = "0xAA 0x02 0xCF 0x01 0x00 0x01 0x00 0x76",
    versionQuery                    = "0xAA 0x01 0x04 0x01 0x00 0x01 0x01 0xAE",
    boostOpen                       = "0xBB 0x02 0xD0 0x01 0x00 0x01 0x01 0x68",
    boostClose                      = "0xAA 0x02 0xD0 0x01 0x00 0x01 0x00 0x78",
    wirelessChargeOpen              = "0xAA 0x02 0xD1 0x01 0x00 0x01 0x01 0x78",
    wirelessChargeClose             = "0xAA 0x02 0xD1 0x01 0x00 0x01 0x00 0x79",
    wirelessChargeStatusQuery       = "0xaa 0x42 0xD2 0x01 0x00 0x00 0x3b",
    keyStatusQuery                  = "0xaa 0x42 0xD3 0x01 0x00 0x00 0x3a",
    batteryTempQuery                = "0xaa 0x42 0xD4 0x01 0x00 0x00 0x3d",
    batteryVoltageQuery             = "0xaa 0x42 0xD5 0x01 0x00 0x00 0x3c",
    voicePlayVol1F                  = "0xaa 0x02 0xD6 0x01 0x00 0x01 0x1f 0x61",  --语音播放音量10
    voicePlayVol10                  = "0xaa 0x02 0xD6 0x01 0x00 0x01 0x10 0x6e",
    setChargeCurrent1000mA          = "0xaa 0x02 0xD7 0x01 0x00 0x02 0x03 0xE8 0x97",
    setLedWhite100                  = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x01 0x64 0x15",
    setLedWhite10                   = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x01 0x0a 0x7b",
    setLedRed100                    = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x02 0x64 0x16",
    setLedRed10                     = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x02 0x0a 0x78",
    setLedGreen100                  = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x03 0x64 0x17",
    setLedGreen10                   = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x03 0x0a 0x79",
    setLedBlue100                   = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x04 0x64 0x10",
    setLedBlue10                    = "0xaa 0x02 0xDB 0x01 0x00 0x02 0x04 0x0a 0x7e",
    setLedOff                       = "0xaa 0x02 0xDB 0x01 0x00 0x01 0x00 0x73",

    getLedStatus                    = "0xaa 0x42 0xDD 0x01 0x00 0x00 0x34", --获取灯板状态（0x02DD）两种回复结果
    getBluetoothMac                 = "0xaa 0x42 0xDC 0x01 0x00 0x00 0x35"
};

local cmdMap = {
    getcurrentstatus_recv           = "0x5a 0xc2 0xda 0x01 0x00 0x01 0x00 0x42",-- 状态解析：回复中第7字节0x01代表测试模式（1），0x00代表正常模式（0）
    testmode_recv                   = "0x5a 0xc2 0xcf 0x01 0x00 0x01 0x00 0x57",
    exittestmoede_recv              = "0x5a 0xc2 0xcf 0x01 0x00 0x01 0x00 0x57",
    versionQuery_recv               = "0x5a 0xc1 0x04 0x01 0x00 0x06 0x56 0x31 0x2e 0x31 0x2e 0x32 0xfc",
    boostOpen_recv                  = "0x5a 0xc2 0xd0 0x01 0x00 0x01 0x00 0x48",
    boostClose_recv                 = "0x5a 0xc2 0xd0 0x01 0x00 0x01 0x00 0x48",
    wirelessChargeOpen_recv         = "0x5a 0xc2 0xd1 0x01 0x00 0x01 0x00 0x49",
    wirelessChargeClose_recv        = "0x5a 0xc2 0xd1 0x01 0x00 0x01 0x00 0x49",
    wirelessChargeStatusQuery_recv  = "0x5a 0xc2 0xd2 0x01 0x00 0x01 0x00 0x4a",
    keyStatusQuery_recv             = "0x5a 0xc2 0xd3 0x01 0x00 0x01 0x00 0x4b",
    batteryTempQuery_recv           = "0x5a 0xc2 0xd4 0x01 0x00 0x01 0x19 0x55",
    batteryVoltageQuery_recv        = "0x5a 0xc2 0xd5 0x01 0x00 0x02 0x0d 0x7a 0x39",
    voicePlayVol1F_recv             = "0x5a 0xc2 0xd6 0x01 0x00 0x01 0x00 0x4e",
    voicePlayVol10_recv             = "0x5a 0xc2 0xd6 0x01 0x00 0x01 0x00 0x4e",
    setChargeCurrent1000mA_recv     = "0x5a 0xc2 0xd7 0x01 0x00 0x01 0x00 0x4f",
    setLedWhite100_recv             = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedWhite10_recv              = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedRed100_recv               = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedRed10_recv                = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedGreen100_recv             = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedGreen10_recv              = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedBlue100_recv              = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedBlue100_recv              = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",
    setLedOff_recv                  = "0x5a 0xc2 0xdb 0x01 0x00 0x01 0x00 0x43",

    getLedStatusErr_recv            = "0x5a 0xc2 0xdd 0x01 0x00 0x01 0x01 0x44", -- --获取灯板状态（0x02DD）异常
    getLedStatus_recv               = "0x5a 0xc2 0xdd 0x01 0x00 0x01 0x00 0x45",  --获取灯板状态（0x02DD) 回复结果正常

    getBluetoothMac_recv            = "0x5a 0xc2 0xdc 0x01 0x00 0x06 0x7f 0x0d 0x05 0x36 0x34 0xf9 0xcf"


};

local LedColor = {
    WhiteLed = "White",
    RedLed   = "Red",
    GreenLed = "Green",
    BlueLed  = "Blue"
};

local function normalizeHexStr(str)
    if not str then return "" end
    local normalized = str:upper()
    normalized = normalized:gsub("0X", "")
    normalized = normalized:gsub("%s+", " "):gsub(" ", ""):gsub(" $", "")
    return normalized
end


function TC51.enableOutput(sequence)
    local flag = sequence and sequence.param1
    if flag == "enable" then
        flag = true
    else
         flag = false
    end
    IT6720Obj:outPutEnable(flag)
    return true
end

function TC51.sendCommandByName(sequence)
    local cmdName = sequence and sequence.param1
    local hexCmd = namedCmds[cmdName]
    print("hexCmd",hexCmd)

    local ret = BLEObj:sendReceiveHex(hexCmd,3000)
    local stringRet = normalizeHexStr(ret)
    print("type ret-",stringRet)
    local sendCmd = cmdName.."_recv"
    local stringsend = normalizeHexStr(cmdMap[sendCmd])

    print("sendCmd is",stringsend)
    if stringRet == stringsend then
        print("PASS")
        return true
    end
    return false
end

function TC51.versionRead(sequence)
    local cmdName = sequence and sequence.param1
    local hexCmd = namedCmds[cmdName]
    local ret = BLEObj:sendReceiveHex(hexCmd,3000)
    print("ret-",ret)
    local stringRet = normalizeHexStr(ret)
    local hexStr = stringRet:gsub("0x", ""):gsub("%s+", ""):upper()
    local versionStart = 13
    local versionLength = 12
    local versionHex = hexStr:sub(versionStart, versionStart + versionLength - 1)
    local version = ""
    for i = 1, #versionHex, 2 do
        local byteHex = versionHex:sub(i, i + 1)
        local charCode = tonumber(byteHex, 16)
        version = version .. string.char(charCode)
    end
    return version
end


function TC51.delete(sequence)
    local handle = sequence.param1 or nil
    BLEObj:deletePair(handle)
    BLEObj:disconnectDevice()
    return true
end

function TC51.scanDevicesWithTimeoutML(sequence)
    local timeout = sequence and sequence.param1 or 10
    local scanList = BLEObj:scanDevicesWithTimeout(timeout)
    if #scanList > 0 then
        return true
    end
    return false
end


function TC51.connectDUTbyBLE(sequence)
    local macAddress=TC51.getMacAddress({param1="macAddr",timeout=3000})
    print("macAddr@@",macAddress)
    if BLEObj:isOpen() then
        local ret = BLEObj:connectTC51(false,macAddress,TC51.BLE_SN:sub(4,-1),6000)
        BLEObj:exitATCmdMode()
        BLEObj:setTerminalString("")
        BLEObj:setDetectLength(4)
        return ret == "done"
    end
end


local scanList={}
function TC51.getMacAddress(sequence)
     local typeName = sequence and sequence.param1
     scanList = BLEObj:getTC51macAddr(10)
    local file = io.open("D:/2.txt", "r")
    local content = file:read("*a")
    print("macAddress#",content)
    file:close()
    if #typeName >5 then
        content = string.match(content,"%x%x:%x%x:%x%x:%x%x:%x%x:%x%x")
        print("content@@@",content)
    else
        content =string.match(content,"%-%d+")
    end
    if not content then
        return false
    end
    return content
end
-- function TC51.connectDUTbyBLE(sequence)
--     local macAddress=TC51.getMacAddress()
--     print("macAddr@@",macAddress)
--     if BLEObj:isOpen() then
--         local ret = BLEObj:connectTC51(false,macAddress,TC51.BLE_SN:sub(4,-1),6000)
--         BLEObj:sendReceive("AT+EXIT",3000)
--         BLEObj:setTerminalString("")
--         BLEObj:setDetectLength(4)
--         return ret == "done"
--     end
-- end



-- local scanList={}
-- function TC51.getMacAddress(sequence)
--     local timeout = sequence and sequence.param1 or 10
--      scanList = BLEObj:getTC51macAddr(timeout)
--     if #scanList>0 then
--         local file = io.open("D:/1.txt", "w+")
--         print("----")
--         for i,v in ipairs(scanList) do
--             local macAddr = scanList[i]["macAddr"]
--             print("yyy",macAddr)
--             file:write(macAddr)
--         end
--         -- file:write("\n")
--         file:close()
--     end
--     local file = io.open("D:/1.txt", "r")
--     local content = file:read("*a")
--     print("macAddress#",content)
--     -- if content == macAddr .. macAddr then
--     --     content = macAddr  -- 处理已存在重复的情况
--     -- end

--     file:close()
--     local content = string.match(content,"%x%x:%x%x:%x%x:%x%x:%x%x:%x%x")
--     return content

-- end

function TC51.recvSend(sequence)
    local cmd ="0xAA 0x42 0xDA 0x01 0x00 0x00 0x33"
    local timeout = 5000
    local sendCmd = BLEObj:sendReceiveHex(cmd,timeout)
    print("status is :",sendCmd)
    time_utils.delay(30000)
--     targetValue = "0x5a 0xc2 0xda 0x01 0x00 0x01 0x01 0x43"
--     if sendCmd ~= targetValue then
--         testcmd = "0xAA 0x02 0xCF 0x01 0x00 0x01 0x01 0x66"
--         BLEObj:sendReceiveHex(testcmd,timeout)
--     end
-- end
    return sendCmd
end


function TC51.restoreStting(sequence) 
    local result = BLEObj:sendReceive("AT+NAME=0,BLE01",3000)
    return true
end


function TC51.LED_Test(sequence)
    local mode = sequence and sequence.param1
    -- local color = sequence and sequence.param2
    local color = ""
    -- mode = mode + 0.0
    local now_time = time_utils.get_format_time_string_ms("yyyy-MM-dd HH:mm:ss")
    print("now_time:"..now_time)
    local year_full, month, day, hour, minute, sec = now_time:match(
        "^(%d%d%d%d)%-(%d%d)%-(%d%d) (%d%d):(%d%d):(%d%d)$"
    )
    today = year_full..month..day
    now_time = year_full..month..day..hour..minute..sec
    print(mode)
    if mode == 1 then
        color = LedColor["WhiteLed"]
        vsObj:sendReceive("CWS,4,2,\""..color.."\"",500)
    elseif mode == 2 then
        color = LedColor["RedLed"]
        vsObj:sendReceive("CWS,4,2,\""..color.."\"",500)
    elseif mode == 3 then
        color = LedColor["GreenLed"]
        vsObj:sendReceive("CWS,4,2,\""..color.."\"",500)
    else
        color = LedColor["BlueLed"]
        vsObj:sendReceive("CWS,4,2,\""..color.."\"",500)
    end
    vsObj:setDetectString("CWN\r")
    vsObj:setTerminalString("\r\n")
    -- vsObj:sendReceive("CWN,1,2,1.00", 1000)
    vsObj:sendReceive("CWN,1,2,"..mode, 500)
    -- vsObj:sendCWNCmd(1, 2, mode)
    -- vsObj:sendReceive("CWN,1,2,"..mode, 1000)
    vsObj:setDetectString("CWS\r")
    -- local ret = vsObj:sendReceive("CWS,6,2,\"20251016\\P1WYP-X-XXXXX-0086\"", 1000)
    -- vsObj:sendCWSCmd(6, 2,"\"20251016\\P1WYP-X-XXXXX-0086\"")
    if TC51.SN == "" then
        TC51.SN = "DUMMY_SN"
    end 
    vsObj:sendReceive("CWS,3,2,\""..TC51.SN.."\"", 500)
    vsObj:sendReceive("CWS,2,2,\""..now_time.."\"",500)
    local ret = vsObj:sendReceive("CWS,6,2,\""..today.."\\"..TC51.SN.."\"",500)
    -- vsObj:sendReceive("CWS,3,2,\""..TC51.SN.."\"",1000)
    -- print(ret)
    vsObj:setDetectString("TRG\r")
    vsObj:sendReceive("TRG", 500)
    -- vsObj:Trig()
    vsObj:setDetectString("@_@")
    -- vsObj:setDetectString("\r")
    vsObj:waitForString(1000)
    local data = vsObj:readString()
    data = string.gsub(data, "@_@\r\n", "")

    vsObj:waitForString(1000)
    local R_val = vsObj:readString()
    R_val = string.gsub(R_val, "@_@\r\n", "")    

    vsObj:waitForString(1000)
    local G_val = vsObj:readString()
    G_val = string.gsub(G_val, "@_@\r\n", "")    

    vsObj:waitForString(1000)
    local B_val = vsObj:readString()
    B_val = string.gsub(B_val, "@_@\r\n", "")    

    data, R_val  = TC51.cutAfterComma(1, data, R_val)
    R_val, G_val = TC51.cutAfterComma(88, R_val, G_val)
    G_val, B_val = TC51.cutAfterComma(88, G_val, B_val)
    data = string.gsub(data, ",", "")
    print("outlier:", data)
    print("R_val:", R_val)
    print("G_val:", G_val)
    print("B_val:", B_val)

    local file = io.open("C:\\vault\\Intelli_log\\FTP\\"..today.."\\"..TC51.SN.."\\"..now_time.."_"..TC51.SN.."_"..color..".csv","a+")
    -- local file = io.open("C:\\vault\\Intelli_log\\FTP\\20251016\\P1WYP-X-XXXXX-0086\\20251015_P1WYP-X-XXXXX-0086_White.csv","a+")
    color = ""
    local num = ""
    for i = 1, 88 do
        if i > 1 then
            num = num .. ","
        end
        num = num .. tostring(i)
    end
    local str = "index," .. num
    print(num)
    file:write(str.."\n")

    R_val = "R," .. R_val
    file:write(R_val.."\n")

    G_val = "G," .. G_val
    file:write(G_val.."\n")

    B_val = "B," .. B_val
    file:write(B_val.."\n")
    file:write("\n")
    file:close()
    if data == nil or data == "" or #data == 1 then
        return false
    else
        return data
    end    
end
    --传参进来，参数一：。。。。 参数二：颜色
    --用vsObj发命令
    --存文件

function TC51.setSN(sequence)
    if sequence and sequence.param1 then
        TC51.SN = sequence.param1
        print("SN:"..TC51.SN)
        return TC51.SN
    end
    return false
end

local extraSec = ""
function TC51.setTime(sequence)
    local now_time = time_utils.get_format_time_string_ms("yyyy-MM-dd HH:mm:ss")
    local year_full, month, day, hour, minute, sec = now_time:match(
        "^(%d%d%d%d)%-(%d%d)%-(%d%d) (%d%d):(%d%d):(%d%d)$"
    )
    extraSec = tonumber(sec)
    -- -- 构造时间字符串
    TC51.TIME = string.format("%s%s%s%s%s\r",
        year_full,
        month,
        day,
        hour,
        minute)
    print("time:",TC51.TIME)
    return TC51.TIME
end

function TC51.cutAfterComma(num, strA, strB)
    local commaCount = 0
    local position = 0

    -- 查找第88个逗号的位置
    for i = 1, #strA do
        if strA:sub(i, i) == "," then
            commaCount = commaCount + 1
            if commaCount == num then
                position = i
                break
            end
        end
    end

    if position > 0 then
        strB = strA:sub(position + 1)..strB  -- 第88个逗号之后的内容
        local strA = strA:sub(1, position)  -- 第88个逗号及之前的内容
        return strA, strB
    else
        return strA, ""  -- 没有第88个逗号，B为空字符串
    end
end

-- function TC51.cutAfter1thComma(strA, strB)
--     local commaCount = 0
--     local position = 0

--     -- 查找第88个逗号的位置
--     for i = 1, #strA do
--         if strA:sub(i, i) == "," then
--             commaCount = commaCount + 1
--             if commaCount == 1 then
--                 position = i
--                 break
--             end
--         end
--     end

--     if position > 0 then
--         strB = strA:sub(position + 1)..strB  -- 第88个逗号之后的内容
--         local strA = strA:sub(1, position)  -- 第88个逗号及之前的内容
--         return strA, strB
--     else
--         return strA, ""  -- 没有第88个逗号，B为空字符串
--     end
-- end


return TC51
