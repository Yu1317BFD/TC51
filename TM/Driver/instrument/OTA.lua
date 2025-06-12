local OTADriver = {}

local time_utils = require("utils.time_utils")
local cbor = require("utils.Cbor")
local hashTran = require("utils.hashTran")
local _FWFolderPath_BLE = "C:\\vault\\Intelli_FW\\BLE"
local device = nil
local requireRev = nil
local macAddr = ""
local hash = ""
local sha = ""
local seqNum = nil
local swapFlag = nil
local version = "0A"
local Flags = "00"
local group_id = "0001"
local object_f = "A4"
local object = "A2"
local UTF = "63"
local offsetItem = "6F6666"
local shaItem = "637368615820"
local data_item = "646461746159"
local len_item  = "636C656E1A00"
local confirm_Item = "67636F6E6669726D"
local confirm_true = "F5"
local confirm_false = "F4"
local hash_item = "64686173685820"
-- Function to read binary file
local function read_binary_file(file_path)
    local file = io.open(file_path, "rb")
    if not file then
        error("Could not open file " .. file_path)
    end
    local content = file:read("*all")
    file:close()
    return content
end

local function split_into_chunks(data, chunk_size_first, chunk_size_other)
    local chunks = {}

    -- 处理第一个chunk
    table.insert(chunks, data:sub(1, chunk_size_first))

    -- 从第一个chunk之后开始处理其他chunk
    local i = chunk_size_first + 1
    while i <= #data do
        table.insert(chunks, data:sub(i, i + chunk_size_other - 1))
        i = i + chunk_size_other
    end

    return chunks
end

local function hex_to_str(hex)
    local str = ''
    for i = 1, #hex, 2 do
        local byte = hex:sub(i, i + 1)  -- 取出两个字符
        str = str..string.format("0x%s", byte).." "
    end
    return str
end

-- Function to simulate sending data
local function send_data(header,chunk)
    -- Here we just print the chunk as a hex string for demonstration purposes
    local hex = ''
    for i = 1, #chunk do
        hex = hex..string.format("0x%02X", chunk:byte(i))..' '
    end

    if header then
        hex = hex_to_str(header)..hex
    end
    
    return device:sendReceiveHex(hex,3000)
end

-- Function to extract substring and remove '0x' and spaces
local function extract_and_clean(hex_string)
    -- Find the position of '0xbf'
    local start_pos = hex_string:find("0xbf")
    if not start_pos then
        return nil, "Start sequence '0xbf' not found"
    end
    
    -- Extract substring from '0xbf' to the end
    local substring = hex_string:sub(start_pos)
    
    -- Remove '0x' and spaces
    local cleaned_string = substring:gsub("0x", ""):gsub("%s", "")
    
    return cleaned_string
end

local function hex_to_bytes(hex)
    local bytes = {}
    for i = 1, #hex, 2 do
        local byte = hex:sub(i, i + 1)  -- 取出两个字符
        table.insert(bytes, tonumber(byte, 16))  -- 将字符转换为十进制数并插入表
    end
    return bytes
end

local function sendFWFileData(firmware)
    if seqNum > 240 then
        seqNum = 17
    end
	local chunk_size_first = 2400
    local chunk_size_other = 2440    -- Adjust the chunk size as needed
    local data_header,response = ''
    local offset = "00"
	-- Read the binary file
	local file_content = read_binary_file(firmware)
	-- Split the file content into chunks
	local chunks = split_into_chunks(file_content, chunk_size_first,chunk_size_other)
    --first package header
    local frimware_data_len = string.format("%X", #file_content)
    sha = string.match(hashTran.getSha256(firmware),"(.+)\n")
	for i, chunk in ipairs(chunks) do
        local data_length = "0"
        if i == 1 then
            seqNum = seqNum + 1
            data_header = object_f..UTF..offsetItem..offset..shaItem..sha..len_item.."0"..string.format("%X", #file_content)..data_item.."0"..string.format("%X", #chunk)
            data_length = data_length..string.format("%X", #chunk+#data_header/2)
            local header_first = version..Flags..data_length..group_id..string.format("%X", seqNum).."01"..data_header
            local header_f =  hex_to_bytes(header_first)
            response = send_data(header_first,chunk)
        else
            seqNum = tonumber(seqNum,16) + 1
            if seqNum == 256 then
                seqNum = 17
            end
            offset = string.match(extract_and_clean(response),"bf63(.-)ff")
            data_header = object..UTF..offset..data_item.."0"..string.format("%X", #chunk)
            data_length = data_length..string.format("%X", #chunk+#data_header/2)
            local header = version..Flags..data_length..group_id..string.format("%X", seqNum).."01"..data_header
            response = send_data(header,chunk)
        end
        if not response then
            return false
        end
        seqNum = response:sub(33,34)
        print('response:',response)
	end
	return true
end

local function reconnect(macAddr)
    device:setTerminalString("")
    device:setDetectString("\r\n")
    local ret = device:sendReceive("+++",3000)
    print('ret:',ret)
    device:setTerminalString("\r\n")
    device:setDetectString("OK\r\n")
    device:setDetectString("SUCCESS")
    ret = device:sendReceive("AT+CONNECT=,"..macAddr,10000)
    print('ret:',ret)
    device:setDetectString("\r\n");
    ret = device:sendReceive("AT+TRX_CHAN=1,26,26",5000)
    print('ret:',ret)
    time_utils.delay(1000)
    ret = device:sendReceive("AT+EXIT",3000)
    print('ret:',ret)
    device:setTerminalString("")
    time_utils.delay(1000)
    device:setDetectLength(4)
    return true
end

local function skipUploadFlag(file_path)
    seqNum = 17
    swapFlag = true 
    local notifiCmd = "080000010000"..string.format("%X", seqNum).."06A0"
    local response = device:sendReceiveHex(hex_to_str(notifiCmd),3000)
    seqNum = seqNum + 1
    local bootLoadInfoCmd = "080000010000"..string.format("%X", seqNum).."08A0"
    local response = device:sendReceiveHex(hex_to_str(bootLoadInfoCmd),3000)
    seqNum = seqNum + 1
    local bootLoadModeCmd = "0800000C0000"..string.format("%X", seqNum).."08A1657175657279646D6F6465"
    local response = device:sendReceiveHex(hex_to_str(bootLoadModeCmd),3000)
    seqNum = seqNum + 1
    local imageListCmd = "080000010001"..string.format("%X", seqNum).."00A0"
    local response = device:sendReceiveHex(hex_to_str(imageListCmd),3000)
    local slot = 0
    for hashmessage in string.gmatch(extract_and_clean(response),"(bf64736c6f74.-f4ff)") do
        -- local stratPoint = string.find(hashmessage,"5820")
        -- local slotHash = string.sub(hashmessage,stratPoint+4,stratPoint+4+63)
        -- print("slotHash"..slot..":",slotHash)
        local slotstr = cbor.hex_to_ascii(hashmessage)
        local slotrev = string.match(slotstr,"version:%s+(.-)\n")
        if string.find(requireRev,slotrev) then
            if slot == 0 then
                swapFlag = false
                print("Image have been in slot0, no need to upload or swap")
            else
                print("Image have been in slot1, no need to upload, just swap")
            end
            return true
        end
        slot = slot + 1
    end
    return false
end


local function confirmFirmware(ifconfirm)
    if seqNum > 240 then
        seqNum = 17
    end
    seqNum = seqNum + 1
    local payload = object..confirm_Item
    if ifconfirm then
        payload = payload..confirm_true..hash_item..hash
    else
        payload = payload..confirm_false..hash_item..hash
    end
    local data_length = string.format("%X", #payload/2)
    print(#payload/2,data_length)
    local cmd = version..Flags.."00"..data_length..group_id..string.format("%X", seqNum).."00"..payload
    cmd = hex_to_str(cmd)
    local response = device:sendReceiveHex(cmd,3000)
    print('response:',response)
    if response then
        return true
    end
    return false
end

local function resetDut(macAddr)
    local resetCmd = "0x0A 0x00 0x00 0x01 0x00 0x00 0x3F 0x05 0xA0"
    local response = device:sendReceiveHex(resetCmd,3000)
    print('response:',response)
    time_utils.delay(30000)
    return reconnect(macAddr)
end

function OTADriver.OTA(macAddr,file_path,BLEObj)
    if BLEObj:isOpen() then
        device = BLEObj
    else
        print("Not BLEObj")
        return false
    end
    requireRev = file_path
    local otaFilePath = JoinPath(_FWFolderPath_BLE, file_path)
    seqNum = 17
    --判断slot0中的固件是否为需要的版本
    -- local skipFlag = skipUploadFlag(otaFilePath)
    -- if swapFlag == false then
    --     return true
    -- end
    -- if not skipFlag then
    --上传FW到slot1中
    if not sendFWFileData(otaFilePath) then
        return false
    end
    seqNum = tonumber(seqNum,16)
    -- end
    -- local erasingAppCmd = "0x0A 0x00 0x00 0x01 0x00 0x3F 0x40 0x00 0xA0"
    -- local response = device:sendReceiveHex(erasingAppCmd,3000)
    -- print('response:',response)
    
    --开始交换slot0和slot1中的内容
    hash = hashTran.gethash(otaFilePath)
    confirmFirmware(false)
    resetDut(macAddr)
    return confirmFirmware(true)
end

return OTADriver