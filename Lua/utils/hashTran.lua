local hashTran = {}

local sha256 = JoinPath(JoinPath(CurrentDir(), "Tools"), "sha256.exe")
function hashTran.getSha256(filePath)
    local file = io.popen(sha256.." "..filePath)  
    local sha = file:read("*a")  
    file:close()  
    print("sha:",sha)  
    return string.upper(sha)
end

local function binToHex(binData)  
    local hexData = ""  
    for byte in string.gmatch(binData, ".") do  
        -- Lua中的string.byte会返回一个介于0到255之间的整数  
        -- 使用string.format("%02X", number)可以将整数转换为两位的十六进制字符串  
        hexData = hexData .. string.format("%02X", string.byte(byte))  
    end  
    return hexData  
end  
  
local function readBinFileToHex(filePath)  
    local file, err = io.open(filePath, "rb")  
    if not file then  
        return nil, "无法打开文件: " .. err  
    end  
  
    local content = file:read("*a") -- 读取全部内容  
    file:close()  
    return binToHex(content)  
end  
  
function hashTran.gethash(filePath)
    local hexStr, err = readBinFileToHex(filePath)
    local hash = "" 
    if err then  
        print(err)  
    else  
        local startPos =  string.find(hexStr,"10002000")
        hash = string.sub(hexStr,startPos+8,startPos+8+63)
        print("Hash:", hash)
    end
    return hash
end

return hashTran

