print("< common > Load common.lua ...")

local _common_ = {}

-- check if key exists in a dictionary
-- e.g. hasKey({["d"] = 4, ["e"] = 5,},"d") => true
function _common_.hasKey(tab, key)
    if not tab or not key then
        return nil
    end
    for k, v in pairs(tab) do
        if k == key then
            return true
        end
    end
    return false
end

-- check if value exists in an array
-- e.g. hasVal({"d", "e",},"d") => true
function _common_.hasVal(valueArr, valueStr)
    for _, value in ipairs(valueArr) do
        if value == valueStr then
            return true
        end
    end
    return false
end

function _common_.split(s, delimt, typenember)
	if s == nil then
		return nil
	end

    if type(delimt) ~= "string" or string.len(delimt) <= 0 then
        return nil
    end
    local start = 1
    local t = {}
    while true do
    local pos = string.find (s, delimt, start, true) -- plain find
        if not pos then
          break
        end
        local tmp = string.sub(s, start, pos - 1)
        if typenember~=nil then
            tmp = tonumber(tmp)
        end
        table.insert (t, tmp)
        start = pos + string.len(delimt)
    end
    local tmp = string.sub(s, start)
    if typenember~=nil then
        tmp = tonumber(tmp)
    end
    table.insert(t, tmp)
    return t
end

function _common_.table_rms(t)
    local mean = _common_.table_avg(t)
    --  local offset = (table_max(t)-table_min(t))/2
    local count = #t
    local sum = 0
    for k, v in pairs(t) do
        sum = sum + (v - mean) ^ 2
    end
    return math.sqrt(sum / count)
end

function _common_.table_sub(t, x1, x2)
    if t == nil or #t == 0 then
        return nil
    end
    local temp = {}
    for i = x1, x2 do
        table.insert(temp, t[i])
    end
    return temp
end

function _common_.reverse_table(t)
    local tmp ={}
    for i = 1, #t do
        local key = #t
        tmp[i] = table.remove(t)
    end
    return tmp
end


local function get_bit(data,bit)
    if(bit == 0) then
        return math.mod(data,2)
    else
        return math.mod(math.floor((data/math.pow(2,bit))),2)
    end
end

function _common_.HextoFloat(hex)
    local src = tonumber(hex);  
    if (src) then
        local t = {};
        for i=0,31 do
            t[#t+1] = get_bit(src, 31-i);
        end     
        local s = t[1];
        local e = 0;
        for i=0, 7 do
            e = e + math.pow(2, 7-i)*t[2+i];
        end
        local m = 0;
        for i=0, 22 do
            m = m + math.pow(2, 22-i)*t[10+i];
        end
        return tonumber((1 + m * math.pow(2, -23)) * math.pow(2, e-127) * math.pow(-1, s));
        
    end
end

function _common_.FloatToHex(float)
    local src = tonumber(float);
    local ret = "";
    if src < 0 then
        ret = "1";
    else
        ret = "0";
    end 

    local AbsValue = math.abs(src);
    local fractional,integral = math.frexp(AbsValue);

    fractional = fractional * 2;
    integral   = integral - 1;

    local bit00_22 = (fractional - 1) * 2^23;
    local temp = bit00_22;
    bit00_22 = math.floor(bit00_22);
    if temp - bit00_22 > 0.5 then
        bit00_22 = bit00_22 + 1;
    end
    local bit23_30 = integral + 127;

    local HexData = {};
    for i=7,0,-1 do
        local base = 2^i;
        if bit23_30 - base >= 0 then
            ret = ret.."1";
            bit23_30 = bit23_30 - base;
        else
            ret = ret.."0";
        end
    end

    for i=22,0,-1 do
        local base = 2^i;
        if bit00_22 - base >= 0 then
            ret = ret.."1";
            bit00_22 = bit00_22 - base;
        else
            ret = ret.."0";
        end
    end

    return string.format("0X%08X",tonumber(ret,2));
end

function _common_.table_avg(t)
    if t == nil or #t == 0 then
        return nil
    end
    local sum = 0
    for k, v in pairs(t) do
        sum = sum + v
    end
    return sum / #t
end

function _common_.table_avg_count(t, a, b)
    if t == nil or #t == 0 then
        return nil
    end
    local sum = 0
    for i = a, b do
        sum = sum + t[i]
    end
    return sum / (b - a + 1)
end

function _common_.RandomNumber(base)
    local randomNum = 1;
    if base and tonumber(base) then
        randomNum = tonumber(base) * randomNum;
    end
    if math.random() > 0.5 then
        randomNum = -1 * randomNum;
    end
    randomNum = randomNum * math.random();
    print("common->>RandomNumber: create random number : ",randomNum);
    return randomNum;
end

function _common_.ParseFileOrFolderName(fileName)
    -- body
    local newName = tostring(fileName);
    newName = string.gsub(newName,"[%*<>/|?:\"\\]*","");
    return newName;
end

function _common_.getFileLineNum(filePath)
    -- body
    local fp = io.open(filePath,"r");
    if fp then
        local exist_data = fp:read("*a");
        fp:close();

        local detectStr = "\r";
        if string.find(exist_data,"\r\n") then
            detectStr = "\r\n"
        elseif string.find(exist_data,"\n") then
            detectStr = "\n"
        end

        local exist_data_table = _common_.split(exist_data,detectStr);
        local newTable = {};
        for i=1,#exist_data_table do
            if exist_data_table[i] ~= "" then
                newTable[#newTable+1] = exist_data_table[i];
            end
        end
        return #newTable,newTable,detectStr;
    end

    return 0;
end

function _common_.EncodeLuaChar(cmd)
    local cmdEx = string.gsub(cmd, "%%", "%%%%");
    cmdEx = string.gsub(cmdEx, "%-", "%%%-");
    cmdEx = string.gsub(cmdEx, "%.", "%%%.");
    cmdEx = string.gsub(cmdEx, "%[", "%%%[");
    cmdEx = string.gsub(cmdEx, "%]", "%%%]");
    cmdEx = string.gsub(cmdEx, "%?", "%%%?");
    cmdEx = string.gsub(cmdEx, "%*", "%%%*");
    cmdEx = string.gsub(cmdEx, "%+", "%%%+");
    cmdEx = string.gsub(cmdEx, "%^", "%%%^");
    cmdEx = string.gsub(cmdEx, "%)", "%%%)");
    cmdEx = string.gsub(cmdEx, "%(", "%%%(");
    -- cmdEx = string.gsub(cmdEx,"%#","%%%#");
    -- cmdEx = string.gsub(cmdEx,"%%","%%%%");
    return cmdEx;
end

function _common_.create_folder(folder)
    local ret = nil;
    ret = os.execute("cd " .. folder); -- check the folder,whether it is exist or not.
    if tonumber(ret) > 0 then -- the folder is not exist
        os.execute("mkdir -p " .. folder); -- create the folder
    end
    return folder
end

print("< common > Load common.lua Success")

function _common_.ToStringEx(value)
    if type(value) == 'table' then
        return _common_.TableToStr(value)
    elseif type(value) == 'string' then
        return "\'" .. value .. "\'"
    else
        return tostring(value)
    end
end

function _common_.TableToStr(t)
    if t == nil then
        return ""
    end
    local retstr = "{"

    local i = 1
    for key, value in pairs(t) do
        local signal = ","
        if i == 1 then
            signal = ""
        end

        if key == i then
            retstr = retstr .. signal .. _common_.ToStringEx(value)
        else
            if type(key) == 'number' or type(key) == 'string' then
                retstr = retstr .. signal .. '[' .. _common_.ToStringEx(key) .. "]=" .. _common_.ToStringEx(value)
            else
                if type(key) == 'userdata' then
                    retstr = retstr .. signal .. "*s" .. _common_.TableToStr(getmetatable(key)) .. "*e" .. "=" ..
                                 _common_.ToStringEx(value)
                else
                    retstr = retstr .. signal .. key .. "=" .. _common_.ToStringEx(value)
                end
            end
        end

        i = i + 1
    end

    retstr = retstr .. "}"
    return retstr
end

function _common_.StrToTable(str)
    if str == nil or type(str) ~= "string" then
        return
    end
    local fun = loadstring("return " .. str)
    if fun then
        return fun()
    end

    return {}
end

return _common_