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

function VSCreator:TRG()
    self:setDetectString("TRG\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("TRG", 1000)
    if string.match(recv, "TRG") then
        return 'TRG success'
    else
        return 'TRG fail'
    end
end

function VSCreator:SendTDCmd(val)
    if val ~= 0 or val ~= 1 then
        print("val is not 0 or 1")
        return false
    end
    self:setDetectString("TD\r")
    self:setTerminalString("\r\n")
    local recv self:sendReceive("TD,"..val)
    if string.match(recv, "TD") then
        print("Send TD Cmd success")
    else
        print("Send TD Cmd fail")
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
        return 'Send CWN SendCWNCmd fail'
    end
end

function VSCreator:SendCWSCmd(colu, line, str)
    self:setDetectString("CWN\r")
    self:setTerminalString("\r\n")
    local recv = self:sendReceive("CWS,"..colu..","..line..",\""..str.."\"", 1000)
    if string.match(recv, "CWS") then
        return 'done'
    else
        return 'Send CWS SendCWSCmd fail'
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

function VSCreator:White_LED_Test()
    -- local date = "20251015"
    -- local sn = "P1WYP-X-XXXXX-0086"
    self:setDetectString("CWN\r")
    self:setTerminalString("\r\n")
    self:sendReceive("CWN,1,2,1.00", 1000)
    -- self:sendReceive("CWS,2,2,1.00")
    self:setDetectString("CWS\r")
    local ret = self:sendReceive("CWS,6,2,\"20251015\\P1WYP-X-XXXXX-0086\"", 1000)
    -- local ret = self:sendReceive("CWS,6,2,\""..date.."\\"..sn.."\"",1000)
    -- self:sendReceive("CWS,3,2,\""..sn.."\"",1000)
    print(ret)
    self:setDetectString("TRG\r")
    self:sendReceive("TRG", 1000)
    self:setDetectString("@_@")
    -- self:setDetectString("\r")
    self:waitForString(500)
    local data = self:readString()
    data = string.gsub(data, ",@_@", "")
    print(data)

    self:waitForString(100)
    local R_val = self:readString()
    R_val = string.gsub(R_val, "@_@\r\n", "")
    print(R_val)
    self:waitForString(100)
    local G_val = self:readString()
    G_val = string.gsub(G_val, "@_@\r\n", "")
    print(G_val)
    self:waitForString(100)
    local B_val = self:readString()
    B_val = string.gsub(B_val, "@_@\r\n", "")
    print(B_val)

    -- local file = io.open("C:\\vault\\Intelli_log\\FTP\\"..day.."\\"..sn.."\\"..date.."_"..sn.."_White.csv","a+")
    local file = io.open("C:\\vault\\Intelli_log\\FTP\\20251013\\P1WYP-X-XXXXX-0086\\20251015_P1WYP-X-XXXXX-0086_White.csv","a+")
    local num = ""
    for i = 1, 88 do
        if i > 1 then
            num = num .. ","
        end
        num = num .. tostring(i)
    end
    local str = "index," .. num
    print(num)
    file:write(str)
    file:write("\n")

    local R_val = "R," .. R_val
    -- file:write("R,")
    file:write(R_val)
    file:write("\n")

    local G_val = "G," .. G_val
    -- file:write("G,")
    file:write(G_val)
    file:write("\n")

    local B_val = "B," .. B_val
    -- file:write("B,")
    file:write(B_val)
    file:write("\n")
    file:close()
    return data
end

local function splitLines(text)
    local lines = {}
    for line in text:gmatch("([^\r\n]+)") do
        table.insert(lines, line)
    end
    return lines
end

return VSCreator