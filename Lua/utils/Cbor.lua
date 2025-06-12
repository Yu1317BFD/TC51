print("< CBOR > Load Cbor.lua ...")

local _Cbor_ = {}

-- Helper function to convert hex string to bytes
local function hex_to_bytes(hex)
    local bytes = {}
    for i = 1, #hex, 2 do
        local byte = tonumber(hex:sub(i, i + 1), 16)
        table.insert(bytes, string.char(byte))
    end
    return table.concat(bytes)
end

-- Function to decode a single CBOR value from a string of bytes
local function decode_cbor(bytes)
    local pos = 1

    local function read_byte()
        local byte = bytes:byte(pos)
        pos = pos + 1
        return byte
    end

    local function read_length(additional_info)
        if additional_info < 24 then
            return additional_info
        elseif additional_info == 24 then
            return read_byte()
        elseif additional_info == 25 then
            return read_byte() * 256 + read_byte()
        elseif additional_info == 26 then
            return read_byte() * 16777216 + read_byte() * 65536 + read_byte() * 256 + read_byte()
        elseif additional_info == 27 then
            return read_byte() * 72057594037927936 + read_byte() * 281474976710656 + read_byte() * 1099511627776 + read_byte() * 4294967296 +
                   read_byte() * 16777216 + read_byte() * 65536 + read_byte() * 256 + read_byte()
        elseif additional_info == 31 then
            return nil -- Indefinite length
        else
            error("Unsupported additional information: " .. additional_info)
        end
    end

    local function decode()
        local initial_byte = read_byte()
        local major_type = math.floor(initial_byte / 32)
        local additional_info = initial_byte % 32

        if major_type == 0 then -- unsigned integer
            return read_length(additional_info)
        elseif major_type == 1 then -- negative integer
            return -1 - read_length(additional_info)
        elseif major_type == 2 then -- byte string
            local length = read_length(additional_info)
            if length then
                local str = bytes:sub(pos, pos + length - 1)
                pos = pos + length
                return str
            else
                -- Handle indefinite length byte string
                local str = {}
                while true do
                    local sub_initial_byte = read_byte()
                    if sub_initial_byte == 0xff then -- Break code for indefinite length
                        break
                    end
                    pos = pos - 1 -- Step back to re-read the initial byte of the chunk
                    table.insert(str, decode())
                end
                return table.concat(str)
            end
        elseif major_type == 3 then -- text string
            local length = read_length(additional_info)
            if length then
                local str = bytes:sub(pos, pos + length - 1)
                pos = pos + length
                return str
            else
                -- Handle indefinite length text string
                local str = {}
                while true do
                    local sub_initial_byte = read_byte()
                    if sub_initial_byte == 0xff then -- Break code for indefinite length
                        break
                    end
                    pos = pos - 1 -- Step back to re-read the initial byte of the chunk
                    table.insert(str, decode())
                end
                return table.concat(str)
            end
        elseif major_type == 4 then -- array
            local length = read_length(additional_info)
            local array = {}
            if length then
                for i = 1, length do
                    table.insert(array, decode())
                end
            else
                -- Handle indefinite length array
                while true do
                    local sub_initial_byte = read_byte()
                    if sub_initial_byte == 0xff then -- Break code for indefinite length
                        break
                    end
                    pos = pos - 1 -- Step back to re-read the initial byte of the element
                    table.insert(array, decode())
                end
            end
            return array
        elseif major_type == 5 then -- map
            local length = read_length(additional_info)
            local map = {}
            if length then
                for i = 1, length do
                    local key = decode()
                    local value = decode()
                    map[key] = value
                end
            else
                -- Handle indefinite length map
                while true do
                    local sub_initial_byte = read_byte()
                    if sub_initial_byte == 0xff then -- Break code for indefinite length
                        break
                    end
                    pos = pos - 1 -- Step back to re-read the initial byte of the key
                    local key = decode()
                    local value = decode()
                    map[key] = value
                end
            end
            return map
        elseif major_type == 7 then -- simple values and floating point numbers
            if additional_info == 20 then
                return false
            elseif additional_info == 21 then
                return true
            elseif additional_info == 22 then
                return nil
            elseif additional_info == 23 then
                return nil
            elseif additional_info == 24 then
                return read_byte()
            elseif additional_info == 25 then
                local byte1 = read_byte()
                local byte2 = read_byte()
                return byte1 * 256 + byte2
            elseif additional_info == 26 then
                local byte1 = read_byte()
                local byte2 = read_byte()
                local byte3 = read_byte()
                local byte4 = read_byte()
                local sign = (byte1 > 0x7f) and -1 or 1
                local exponent = ((byte1 % 0x80) * 2^24 + byte2 * 2^16 + byte3 * 2^8 + byte4) / 2^23 - 127
                local mantissa = 1.0 + (byte4 + byte3 * 2^-8 + byte2 * 2^-16 + byte1 % 0x80 * 2^-24)
                return sign * mantissa * 2^exponent
            elseif additional_info == 27 then
                local byte1 = read_byte()
                local byte2 = read_byte()
                local byte3 = read_byte()
                local byte4 = read_byte()
                local byte5 = read_byte()
                local byte6 = read_byte()
                local byte7 = read_byte()
                local byte8 = read_byte()
                local sign = (byte1 > 0x7f) and -1 or 1
                local exponent = ((byte1 % 0x80) * 2^24 + byte2 * 2^16 + byte3 * 2^8 + byte4) / 2^20 - 1023
                local mantissa = 1.0 + (byte5 * 2^-16 + byte6 * 2^-24 + byte7 * 2^-32 + byte8 * 2^-40)
                return sign * mantissa * 2^exponent
            else
                error("Unsupported simple value or floating point type: " .. additional_info)
            end
        else
            error("Unsupported major type: " .. major_type)
        end
    end

    return decode()
end

-- Function to convert CBOR hex to ASCII string
function _Cbor_.hex_to_ascii(cbor_hex)
    local cbor_bytes = hex_to_bytes(cbor_hex)
    local decoded_data = decode_cbor(cbor_bytes)

    if type(decoded_data) == "string" then
        return decoded_data
    elseif type(decoded_data) == "table" then
        local result = ""
        for k, v in pairs(decoded_data) do
            result = result .. tostring(k) .. ": " .. tostring(v) .. "\n"
        end
        return result
    else
        return tostring(decoded_data)
    end
end

-- -- Example usage
-- local cbor_hex = "bf64736c6f74006776657273696f6e65312e312e3464686173685820fbc3ab374ac119530552957a4bbf3893b295ed7968c83f9bbda88125b4edc6eb68626f6f7461626c65f56770656e64696e67f469636f6e6669726d6564f566616374697665f5697065726d616e656e74f4ff"
-- local ascii_output = _Cbor_.hex_to_ascii(cbor_hex)
-- print(string.match(ascii_output,"version:%s+(.-)\n"))

print("< CBOR > Cbor.lua Success")
return _Cbor_
