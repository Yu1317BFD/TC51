print("< ECB > Load instrument.ECB.lua....")
local DeviceName = "ECB_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
local ECB = ZmqDevice:inherit()
local time_utils = require("utils.time_utils")
local json = require("dkjson");
ECB.locker = InstrumentLocker()
ECB.locker:createInstrumentLocker("ECB")
ECB.type = "serial"
ECB.nameList = {
    ECB = "ECB_deviceName" -- Object name  = Device name
};

function ECB:openCom(deviceName)
    self.locker:lockInstrument()
    print("====================================================>>>")
    print("       Opening ECB Port            ");
    self:setTerminalString("\r\n")
    time_utils.sleep(100)
    self:setDetectString("\r\n");
    self:setSerialPort("9600,n,8,1")
    self:setFlowControl("None", true, false)
    if self:open(deviceName) then
        print("open success")
        time_utils.sleep(100)
        return true;
    else
        print("       Opening ECB fail           ");
        return false;
    end
end

function ECB:ctrlBox(motion)
    local expectStatus = ""
    if motion == "open" then
        expectStatus =  self:sendReceive("open",3000)
    elseif motion == "close" then
        expectStatus = self:sendReceive("close",3000)
    else
        return "error cmd"
    end
    local status = self:sendReceive("status",3000)
    return expectStatus == status
end




print("< ECBCore > Load instrument.ECBCore.lua Success")
return ECB