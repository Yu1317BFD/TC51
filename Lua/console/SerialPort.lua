-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libSerial2Lua")
print("load libSerial2Lua.dylib")
local CommInterface = require("console.CommInterface")
local SerialPort = CommInterface:inherit()
SerialPort.deviceList = {};
SerialPort.deviceName = "BaseSerialDevice";
SerialPort.version = "0.0.0"
SerialPort.terminal = "\r\n";


function SerialPort:getVersion()
    return libSerial2Lua.Serial2Lua.GetVersion()
end

function SerialPort:new(deviceName)
    if SerialPort.deviceList[deviceName] then
        return SerialPort.deviceList[deviceName];
    end
    
    local clone = self:inherit()
    clone.deviceName = deviceName;
    clone.obj = libSerial2Lua.Serial2Lua();
    SerialPort.deviceList[deviceName] = clone;
    return clone;
end

function SerialPort:listAll()
    local serialArr = {}
    local serialStr = libSerial2Lua.SerialEnum:List();
    for mt in string.gmatch(serialStr, "(.-);") do
        serialArr[#serialArr + 1] = mt;
    end

    return serialArr;
end

function SerialPort:delete()
    if self.obj then
        self.obj:Close()
        self.obj = nil
    end

    if SerialPort.deviceList[self.deviceName] then
        SerialPort.deviceList[self.deviceName] = nil
    end
end

function SerialPort:deleteAll()
    for k, v in pairs(SerialPort.deviceList) do
        v:delete()
    end
end

function SerialPort:setKeepAliveTime(timeoutMs)
    if self.obj == nil then
        print("SerialPort:setKeepAliveTime error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetKeepAliveTime(timeoutMs);
end

function SerialPort:setFlowControl(mode, RtsOn, DtrOn)
    if self.obj == nil then
        print("SerialPort:setFlowControl error: invoke 'new' to create instance first!");
        return nil
    end

    local modeList = {None = 0, CtsRts = 1, CtsDtr = 2, DsrRts = 3, DsrDtr = 4, XonXoff = 5}
    local sMode = modeList[mode]
    assert(sMode, "invalid mode: " .. tostring(mode))
    return self.obj:SetFlowControl(sMode, RtsOn, DtrOn);
end

function SerialPort:updateFlowControl(mode, RtsOn, DtrOn)
    if self.obj == nil then
        print("SerialPort:updateFlowControl error: invoke 'new' to create instance first!");
        return nil
    end

    local modeList = {None = 0, CtsRts = 1, CtsDtr = 2, DsrRts = 3, DsrDtr = 4, XonXoff = 5}
    local sMode = modeList[mode]
    assert(sMode, "invalid mode: " .. tostring(mode))
    return self.obj:UpdateFlowControl(sMode, RtsOn, DtrOn);
end

function SerialPort:setSerialPort(setting) -- "115200,n,8,1"
    if self.obj == nil then
        print("SerialPort:setSerialPort error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetSetting(setting) == 0;
end

function SerialPort:updateSetting(setting) -- Type:string example:"115200,n,8,1"
    if self.obj == nil then
        print("SerialPort:updateSetting error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:UpdateSetting(setting);
end

function SerialPort:setDetectCallBack(detectString, rFuncPt)
    if self.obj == nil then
        print("SerialPort:setDetectCallBack error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:SetDetectCallBack(detectString, rFuncPt, self)
end

function SerialPort:startLoopThread(pData, pLen, delayMs)
    if self.obj == nil then
        print("SerialPort:startLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StartLoopThread(pData, pLen, delayMs)
end

function SerialPort:stopLoopThread()
    if self.obj == nil then
        print("SerialPort:StopLoopThread error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:StopLoopThread()
end

function SerialPort:openDebugLog(logPath)
    return self.obj:OpenDebugLog(logPath)
end

function SerialPort:writeDebugLog(log)
    return self.obj:WriteDebugLog(log)
end

function SerialPort:closeDebugLog()
    return self.obj:CloseDebugLog()
end

if (...) == nil then
    local TestDevice = SerialPort:new("TestSerialDevice")
    local addrOrComm = "/dev/cu.Bluetooth-Incoming-Port"
    TestDevice:testEntry(addrOrComm)
    TestDevice:delete()
end

return SerialPort
