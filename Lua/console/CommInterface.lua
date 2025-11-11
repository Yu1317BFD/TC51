local CommInterface = {};
CommInterface.terminal = "\r\n";
CommInterface.obj = nil;
CommInterface.deviceName = nil;
CommInterface.version = "0.0.0"

function CommInterface:inherit()
    local clone = {};
    for k, v in pairs(self) do
        clone[k] = v;
    end
    return clone;
end

function CommInterface:isOpen()
    return self.obj:IsOpen()
end

function CommInterface:open(addrOrCom) -- Type:string example:"127.0.0.1:7601"(tcp) "COM3"(winsow serial) "/dev/cu.usbserial-AQ00Q62C"(mac serial)
    return self.obj:Open(addrOrCom) == 0;
end

function CommInterface:close()
    return self.obj:Close() == 0;
end

function CommInterface:openLogFile(logPath1, logPath2)
    return self.obj:OpenLogFile(logPath1, logPath2);
end

function CommInterface:writeLog(log)
    return self.obj:WriteLog(log)
end

function CommInterface:closeLogFile()
    return self.obj:CloseLogFile()
end

function CommInterface:clearBuffer()
    return self.obj:ClearBuffer()
end

function CommInterface:setLogLineEnd(Regex)
    return self.obj:SetLogLineEnd(tostring(Regex))
end

function CommInterface:setLogLineEndCount(count)
    return self.obj:SetLogLineEndCount(count)
end

function CommInterface:setDetectString(Regex) -- Type:string example:"\r\n"
    self.obj:SetDetectLength(0)
    return self.obj:SetDetectString(Regex)
end

function CommInterface:getDetectString()
    return self.obj:GetDetectString()
end

function CommInterface:setBufferFilePath(filePath)
    return self.obj:SetBufferFilePath(filePath)
end

function CommInterface:setDetectString2(Regex) -- Type:string example:"\r\n"
    self.obj:SetDetectLength(0)
    return self.obj:SetDetectString2(Regex)
end

function CommInterface:setDetectLength(length)
    self.obj:SetDetectString("")
    self.obj:SetDetectString2("")
    return self.obj:SetDetectLength(length);
end

function CommInterface:waitForString(timeout)
    if not self:isOpen() then
        print("CommInterface:WaitForString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    return self.obj:WaitDetect(timeout)
end

function CommInterface:waitForLength(timeout)
    if not self:isOpen() then
        print("CommInterface:WaitForLength:device not open(" .. self.deviceName .. ")");
        return false;
    end

    return self.obj:WaitDetectLength(timeout)
end

function CommInterface:getTerminalString()
    return self.terminal;
end

function CommInterface:setTerminalString(Regex)
    self.terminal = Regex;
end

function CommInterface:writeString(str)
    if not self:isOpen() then
        print("CommInterface:writeString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    print(self.deviceName .. " Send:", str)
    local newStr = str .. self.terminal
    local cnt = self.obj:WriteString(newStr)
    return cnt == #newStr
end

function CommInterface:writeBytes(str, len)
    if not self:isOpen() then
        print("CommInterface:WriteBytes:device not open(" .. self.deviceName .. ")");
        return false;
    end

    print(self.deviceName .. " Send:", str);
    local cnt = self.obj:WriteBytes(str .. self.terminal, len + #self.terminal);
    return cnt == (len + #self.terminal)
end

-- sample : "0x32 0x22 0x44"
function CommInterface:writeHexString(str)
    if not self:isOpen() then
        print("CommInterface:WriteHexString:device not open(" .. self.deviceName .. ")");
        return false;
    end

    local temp = str .. " ";

    local cmd = "";
    local len = 0;
    for v in string.gmatch(temp, "([0xX]+%x+) ") do
        cmd = cmd .. string.char(tonumber(v));
        len = len + 1;
    end

    print(self.deviceName .. " Send hex data:", str);
    local cnt = self.obj:WriteBytes(cmd, len);
    return cnt > 0;
end

function CommInterface:readString()
    local ret = self.obj:ReadString();
    print(self.deviceName .. " Recv:", tostring(ret));
    return ret
end

function CommInterface:readBufferFile()
    return self.obj:ReadBufferFile();
end

-- sample : "0x32 0x22 0x44 "
function CommInterface:readHexString()
    local ret = self.obj:ReadHexString();
    print(self.deviceName .. " Recv hex data:", tostring(ret));
    return ret
end

function CommInterface:createIPC(reply, publisher)
    return self.obj:CreateIPC(reply, publisher);
end

function CommInterface:setRepOpt(needReply, timeout)
    return self.obj:SetRepOpt(needReply, timeout);
end

function CommInterface:setPubOpt(needPub)
    return self.obj:SetPubOpt(needPub);
end

function CommInterface:publishBytes(data, len)
    return self.obj:PublishBytes(data, len);
end

function CommInterface:publishString(str)
    return self.obj:PublishString(str);
end

function CommInterface:getAliveStatus()
    return self.obj:GetAliveStatus();
end

function CommInterface:waitReadString(timeout)
    self:waitForString(timeout);
    return self:readString();
end

function CommInterface:sendReceive(cmd, timeout, len)
    if not self:isOpen() then
        print("CommInterface:sendReceive:device not open(" .. self.deviceName .. ")");
        return;
    end

    local loclen = len or #cmd;
    self:clearBuffer();
    self:writeBytes(cmd, loclen);
    self:waitForString(timeout);
    return self:readString();
end

function CommInterface:sendReceiveHex(cmd, timeout)
    print("wait sendReceivehex")

    if not self:isOpen() then
        print("CommInterface:sendReceiveHex:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:writeHexString(cmd);
    print("cmd is",cmd)
    self:waitForLength(timeout);
    return self:readHexString();
end

function CommInterface:sendReceiveHexEx(cmd, timeout)
    if not self:isOpen() then
        print("CommInterface:sendReceiveHexEx:device not open(" .. self.deviceName .. ")");
        return;
    end

    self:clearBuffer();
    self:writeHexString(cmd);
    self:waitForString(timeout);
    return self:readHexString();
end

function CommInterface:testEntry(addrOrComm)
    if self:open(addrOrComm) then
        print(self.deviceName .. " open successful")
        self:setDetectString(self.terminal)
        while true do
            print("Please input command(close/open/read:xx/send:xx/detect:xx/exit):")
            local cmd = io.read()
            if cmd == "close" then
                self:close()
            elseif cmd == "open" then
                print(self.deviceName .. " open result:",self:open(addrOrComm))
            elseif string.find(cmd,"read:") then
                local timeout = string.sub(cmd,6,#cmd)
                timeout = tonumber(timeout)
                local recv = self:waitReadString(timeout);
                -- print("recv:",recv)
            elseif string.find(cmd,"send:") then
                local newCmd = string.sub(cmd,6,#cmd)
                newCmd = newCmd:gsub("\\r","\r")
                newCmd = newCmd:gsub("\\n","\n")
                self:writeString(newCmd)
                -- print("send:",newCmd)
            elseif string.find(cmd,"detect:") then
                local detect = string.sub(cmd,8,#cmd)
                detect = detect:gsub("\\r","\r")
                detect = detect:gsub("\\n","\n")
                self:setDetectString(detect)
            elseif cmd == "exit" then
                self:close()
                break;
            else
                print("invalid command")
            end            
        end
    else
        print(self.deviceName .. "SerialPort open fail")
    end
end

return CommInterface
