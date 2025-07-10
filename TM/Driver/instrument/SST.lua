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
    sstObj:setDetectString("OK>");
    sstObj:setTerminalString("\r\n")
    sstObj:setSerialPort(setting or "57600,n,8,1")
    if sstObj:open(tostring(port)) then
        return true;
    else
        print("       Opening SST Core Board fail           ");
        return false;
    end
end



function _SST_.run(index)
    local cmd = "RUN "..index
    local ret = sstObj:sendReceive(cmd, 60000)
    if string.find(ret, "Leave") then
        return true
    else
        return false
    end
end

print("< SSTCore > Load instrument.SSTCore.lua Success")
return _SST_
