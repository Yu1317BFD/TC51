print("< IT6720 > Load instrument.IT6720.lua....")
local DeviceName = "IT6720_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
local IT6720 = ZmqDevice:inherit()
local time_utils = require("utils.time_utils")
local json = require("dkjson");
IT6720.locker = InstrumentLocker()
IT6720.locker:createInstrumentLocker("IT6720")
IT6720.type = "serial"
IT6720.nameList = {
    IT6720 = "IT6720_deviceName" -- Object name  = Device name
};

function IT6720:openCom(deviceName)
    self.locker:lockInstrument()
    print("====================================================>>>")
    print("       Opening IT6720 Port            ");
    self:setTerminalString("")
    time_utils.sleep(1000)
    -- self:setDetectString("\r\n");
    self:setDetectLength(26)
    self:setSerialPort("4800,n,8,1")
    self:setFlowControl("None", true, false)
    if self:open(deviceName) then
        print("open success")
        time_utils.sleep(100)
        return true;
    else
        print("       Opening IT6720 fail           ");
        return false;
    end
end



local function calculateChecksum(hexString)    
    -- 将十六进制字符串转换为字节数组
    local bytes = {}
    for i = 1, #hexString, 2 do
        local byteString = hexString:sub(i, i+1)
        table.insert(bytes, tonumber(byteString, 16))
    end
    
    -- 计算累加和（取低8位）
    local checksum = 0
    for _, byte in ipairs(bytes) do
        checksum = (checksum + byte) % 256  -- 取低8位
    end
    -- checksum:format("%02X", checksum)
    return string.format("%02X", checksum)
    -- return true
end

local function hex_to_str(hex)
    local str = ''
    for i = 1, #hex, 2 do
        local byte = hex:sub(i, i + 1)  -- 取出两个字符
        str = str..string.format("0x%s", byte).." "
    end
    return str
end

local function targetTohex(target)
    local hex = string.format("%X", target*1000)
    
    -- 补零确保偶数长度
    if #hex % 2 ~= 0 then
        hex = "0" .. hex
    end
    
    -- 反转字节顺序
    local result = {}
    for i = #hex, 1, -2 do
        table.insert(result, hex:sub(i-1, i))
    end
    if #result < 3 then
        table.insert(result,"00")
    end
    return table.concat(result)
end


function IT6720:remoteEnable()
    local cmd = "AA012001000001000000000000000000000000000000000000"
    local checksum =  calculateChecksum(cmd)
    local remoteEnCmd = cmd..checksum
    local response = self:sendReceiveHex(hex_to_str(remoteEnCmd),3000)
    if string.find(response, "0x80") then
        print("remote enable done")
        return true
    end
    return false
end

function IT6720:voltSet(targetVolt)
    local systeamFrame = "00010000000000000000000000000000000000"
    local startFrame = "AA0123"
    local voltFrame = targetTohex(targetVolt)
    local cmd = startFrame..voltFrame..systeamFrame
    local checksum = calculateChecksum(cmd)
    cmd = cmd..checksum
    local response = self:sendReceiveHex(hex_to_str(cmd),3000)
    if string.find(response, "0x80") then
        print("volt setting done")
        return true
    end
    return false
end

function IT6720:currSet(targetCurr)
    local systeamFrame = "00010000000000000000000000000000000000"
    local startFrame = "AA0124"
    local currFrame = targetTohex(targetCurr)
    local cmd = startFrame..currFrame..systeamFrame
    local checksum = calculateChecksum(cmd)
    cmd = cmd..checksum
    local response = self:sendReceiveHex(hex_to_str(cmd),3000)
    if string.find(response, "0x80") then
        print("curr setting done")
        return true
    end
    return false
end

function IT6720:outPutEnable(flag)
    local systeamFrame = "000100000000000000000000000000000000000000"
    local startFrame = "AA0121"
    local enFrame = "00"
    if flag then
        enFrame = "01"
    end
    local cmd = startFrame..enFrame..systeamFrame
    local checksum = calculateChecksum(cmd)
    cmd = cmd..checksum
    local response = self:sendReceiveHex(hex_to_str(cmd),3000)
    if string.find(response, "0x80") then
        print("output setting done")
        return true
    end
    return false
end

function IT6720:readCurrent()
    local systeamFrame = "00000000000000000000000000000000000000000000"
    local startFrame = "AA0126"
    local checksum = "D1"
    local cmd = startFrame..systeamFrame..checksum
    local response = self:sendReceiveHex(hex_to_str(cmd),3000)
    local response_bytes = {}
    for bytes_str in response:gmatch("([^%s]+)") do
        table.insert(response_bytes, bytes_str)
    end
    local byte4_str = response_bytes[4]
    print("byte4_str:", byte4_str)
    local byte5_str = response_bytes[5]
    print("byte5_str:", byte5_str)
    -- local byte4_dec = tonumber(byte4_str:sub(3), 16)
    -- print("byte4_dec:", byte4_dec)
    -- local byte5_dec = tonumber(byte5_str:sub(3), 16)
    -- print("byte5_dec:", byte5_dec)
    local curr = (byte5_str * 256) + byte4_str
    -- local curr = tonumber(curr_hex:sub(3), 16)
    print("curr:", curr)
    return curr
end

function IT6720:readCurrent()
    local systeamFrame = "00000000000000000000000000000000000000000000"
    local startFrame = "AA0126"
    local checksum = "D1"
    local cmd = startFrame..systeamFrame..checksum
    local response = self:sendReceiveHex(hex_to_str(cmd),3000)
    local response_bytes = {}
    for bytes_str in response:gmatch("([^%s]+)") do
        table.insert(response_bytes, bytes_str)
    end
    local byte6_str = response_bytes[6]
    print("byte6_str:", byte6_str)
    local byte7_str = response_bytes[7]
    print("byte7_str:", byte7_str)
    local byte8_str = response_bytes[8]
    print("byte8_str:", byte6_str)
    local byte9_str = response_bytes[9]
    print("byte9_str:", byte9_str)
    local volt = (byte9_str * 256) + (byte8_str * 256) + (byte7_str * 256) + byte6_str
    print("volt:", volt)
    return volt
end


print("< IT6720Core > Load instrument.IT6720Core.lua Success")
return IT6720