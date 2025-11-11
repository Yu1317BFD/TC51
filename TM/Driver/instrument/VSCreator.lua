local json = require("dkjson")
-- local VSCreator = require("console.TcpClient")
local ZmqDevice = require("console.ZmqDevice")

local VSCreator = ZmqDevice:inherit()
VSCreator.type = "libTcp"
VSCreator.nameList = {
    VSCreator = "VSCreator_deviceName"
}

-- local vsCorePath = JoinPath(JoinPath(JoinPath(CurrentDir(), "Tools"), "visaCore"), "commonVisa.py")
-- print(VSCorePath)
-- local VSDeviceList = {}

local WhiteLed = "White"
local RedLed = "Red"
local GreenLed = "Green"
local BlueLed = "Blue"

function VSCreator:new(deviceName)
    local instance = ZmqDevice:new(deviceName, "libTcp")
    setmetatable(instance, self)
    self.__index = self
    return instance
end


-- function VSCreator:openVSPort()
--     local addrOrComm = "192.168.0.10:8500"
--     self:open(addrOrComm)
--     self:setDetectString("\n")
--     self:setTerminalString("")
--     -- client:settimeout(5)
--     return true
-- end

-- function VSCreator:Trig()
--     self:setDetectString("TRG\r")
--     self:setTerminalString("\r\n")
--     -- self:writeString("TRG\r\n")
--     -- self:readString()

--     local ret = self:sendReceive("TRG", 5000)
--     -- return ret
--     self:setDetectString("@_@")
--     self:waitForString(500);
--     local data = self:readString()
--     print(data)
--     return string.gsub(ret, "\r" ,"")
-- end

function VSCreator:Trig()
    self:setDetectString("TRG\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("TRG", 1000)
    if string.match(recv, "TRG") then
        return 'done'
    else
        return 'trig fail'
    end
end

function VSCreator:SendTDCmd(num)
    if num ~= 0 or num ~= 1 then
        print("-----param error-----")
        return false
    end
    self:setDetectString("TRG\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("TD,"..num, 1000)
    if string.match(recv, "TD") then
        return 'done'
    else
        return 'Send TD Cmd fail'
    end
end

function VSCreator:SendCWNCmd(colu, line, value)
    value = value +0.0
    self:setDetectString("CWN\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("CWN,"..colu..","..line..","..value.."", 1000)
    if string.match(recv, "CWN") then
        return 'done'
    else
        return 'Send CWN Cmd fail'
    end
end

function VSCreator:SendCWSCmd(colu, line, str)
    self:setDetectString("CWN\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("CWS,"..colu..","..line..",\""..str.."\"", 1000)
    if string.match(recv, "CWS") then
        return 'done'
    else
        return 'Send CWS Cmd fail'
    end
end

function VSCreator:readTime()
    self:setDetectString("TR,\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("TR", 1000)
    recv = string.gsub(recv, ",", "")
    local date = ""
    if string.match(recv, "TR") then
        self:setDetectString("\r\n")
        date = self:readString()
        return 'done'
    else
        return 'read vscreator time fail'
    end
    return date
end

return VSCreator