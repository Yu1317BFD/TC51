print("< Demo2 > Load instrument.Demo2.lua....")
local SerialPort = require("console.SerialPort")
local Demo2 = SerialPort:inherit()
local func_open = Demo2.open
local time_utils = require("utils.time_utils")

Demo2.atATmode = false
Demo2.scanDeviceList = {}
Demo2.nameList = {
    BLEDevice = "Demo2_deviceName" -- Object name  = Device name
};

function Demo2:open(addrOrCom)
    self:setDetectString("\r\n")
    self:setTerminalString("\r\n")
    self:setSerialPort("115200,n,8,1")
    self:setFlowControl("None", true, false)
    self:openLogFile("C:\\vault\\Intelli_log\\uart_log\\ble.txt")
    return func_open(self, addrOrCom)
end

--[[
    Description: 
        restart ble device, device will exit AT mode.

    Param:
        nil

    Return:
        string, 'done' if success
--]]

function Demo2:restart()
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmd = "AT+RESTART"
    self:setDetectString("DEVICE START\r\n")
    local recv = self:sendReceive(cmd, 3000)
    self:setDetectString("\r\n")
    if recv and string.match(recv, "DEVICE START") then
        self.atATmode = false
        return "done"
    else
        error("Demo2.lua: restart fail")
    end
end



--[[
    Description: 
        entry AT mode

    Param:
        nil

    Return:
        string, 'done' if success
--]]
function Demo2:entryATCmdMode()
    if self.atATmode then
        return 'done'
    end

    self:setTerminalString("")
    self:setDetectString("\r\n")
    local recv = self:sendReceive("+++", 1000)
    self:setTerminalString("\r\n")
    if string.match(recv, "OK") then
        self:setDetectString("OK\r\n")
        self.atATmode = true
        return 'done'
    else
        recv = self:sendReceive("AT+STATUS?", 1000)
        if string.match(recv, "OK") then
            self:setDetectString("OK\r\n")
            self.atATmode = true
            return 'done'
        elseif string.find(recv,"ERROR") or recv == "" then
            -- return self:reconnectATCmdMode()
        end
    end
end

if (...) == nil then
    local TestDevice = Demo2:new("TestTcpDevice")
    local addrOrComm = "127.0.0.1:7600"
    TestDevice:restart(addrOrComm)
    TestDevice:delete()
end

print("< Demo2 > Load instrument.Demo2.lua Success")

return Demo2
