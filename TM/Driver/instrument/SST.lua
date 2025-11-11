print("< SSTCore > Load instrument.SSTCore.lua....")
local _SST_ = {}
local DeviceName = "SSTCore_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
local sstObj = ZmqDevice:new("COM4", "serial")
local time_utils = require("utils.time_utils")
local json = require("dkjson");

local sstObj = ZmqDevice:new("SSTSerial", "serial")


function _SST_.open(port, setting)
    print("====================================================>>>")
    print("       Opening SST Core Board Port            ");
    print("SST Device : ", sstObj);
    sstObj:setDetectString("\r\n");
    sstObj:setTerminalString("\n")
    sstObj:setSerialPort(setting or "57600,n,8,1")
    if sstObj:open(tostring(port)) then
        return true;
    else
        print("       Opening SST Core Board fail           ");
        return false;
    end
end



function _SST_.run(sequence)
    -- for i = 1,60 do 
    --     local now_time = time_utils.get_format_time_string_ms("yyyy-MM-dd HH:mm:ss")
    --     -- print("now", now_time)
    --     local year_full, month, day, hour, minute, sec = now_time:match(
    --         "^(%d%d%d%d)%-(%d%d)%-(%d%d) (%d%d):(%d%d):(%d%d)$"
    --     )
    --     extraSec = tonumber(sec)
    --     if extraSec > 10 then
            

    sstObj:setDetectString("Enter a Command");
    local index = sequence.param1
    local cmd = "RUN "..index.."\r"
    local ret = sstObj:sendReceive(cmd, 60000)
    sstObj:clearBuffer()
    if string.find(ret, "Leave ") then
        return true
    else
        return false
    end
end

print("< SSTCore > Load instrument.SSTCore.lua Success")
return _SST_
