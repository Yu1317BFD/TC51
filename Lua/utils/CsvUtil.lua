print("< CsvUtil > Load utils.CsvUtil.lua ...")
--[[---------------------------------
--Version : V1.0
--Author  : Yuekie
--Date    : 20170122
--Comment : First Relese

--Version : V1.1
--Author  : Yuekie
--Date    : 20170122
--Comment : -- add LINE_KEY invalid judgement.

--Version : V1.2
--Author  : Yuekie
--Date    : 20210723
--Comment : -- rename file name to 'CsvUtil'.
--]] ---------------------------------

local _CsvUtil_ = {};

local function split(str, delimiter)
    if (delimiter == '') then
        return false
    end
    local pos, arr = 0, {}
    -- for each divider found  
    for st, sp in function()
        return string.find(str, delimiter, pos, true)
    end do
        table.insert(arr, string.sub(str, pos, st - 1))
        pos = sp + 1
    end
    table.insert(arr, string.sub(str, pos))
    return arr
end

local function getIndexForValue(table, value)
    -- body
    for k, v in pairs(table) do
        -- print(k,v)
        if value == v then
            return k;
        end
    end

    return nil;
end

local function getCsvDataTabel(csvData)
    local split_key = "\n";
    if csvData == nil or csvData == "" then
        print("CsvUtil->>getCsvDataTabel: invalid csv data");
        return nil, "invalid csv data";
    end

    local csvDataRel = tostring(csvData);
    if string.find(csvDataRel, "\r\n") then
        split_key = "\r\n";
    elseif string.find(csvDataRel, "\r") then
        split_key = "\r";
    elseif string.find(csvDataRel, "\n") then
        split_key = "\n";
    end

    return split(csvDataRel, split_key);
end

function _CsvUtil_.GetDictData(csvData, line_key, header_index)
    local keyTable = {};
    local keyIndex = 1;
    local csvBuffer = {};
    local lineDataTable = getCsvDataTabel(csvData);

    local LINE_KEY = "TID";
    if line_key then
        LINE_KEY = line_key;
    end

    local HEADER_INDEX = 1;
    if header_index then
        HEADER_INDEX = header_index;
    end

    if #lineDataTable > 1 then
        for i, v in ipairs(lineDataTable) do
            if i >= HEADER_INDEX then
                if i == HEADER_INDEX then
                    keyTable = split(v, ",");
                    keyIndex = getIndexForValue(keyTable, LINE_KEY);

                    if keyIndex == nil then
                        print("CsvUtil->>invalid param2,can not find this string from csv title");
                        return nil, "invalid param2,can not find this string from csv title"
                    end
                else
                    local contTbale = split(v, ",");
                    if #contTbale == #keyTable then
                        local lineKey = contTbale[keyIndex];
                        lineKey = split(lineKey, " ")[1];
                        csvBuffer[lineKey] = {};

                        for i2, v2 in ipairs(contTbale) do
                            csvBuffer[lineKey][keyTable[i2]] = v2;
                        end
                    end
                end
            end
        end

        print("CsvUtil->>GetDictData complete");
        return csvBuffer;
    else
        print("CsvUtil->>GetDictData: csv data item less than 2");
        return nil, "csv data item less than 2";
    end
end

function _CsvUtil_.GetArrayData(csvData, header_index)
    local keyTable = {};
    local csvBuffer = {};
    local lineDataTable = getCsvDataTabel(csvData);
    local lineCount = 0;
    local HEADER_INDEX = 1;
    if header_index then
        HEADER_INDEX = header_index;
    end

    if #lineDataTable > 1 then
        for i, v in ipairs(lineDataTable) do
            if i >= HEADER_INDEX then
                if i == HEADER_INDEX then
                    keyTable = split(v, ",");
                else
                    local contTbale = split(v, ",");
                    if #contTbale == #keyTable then
                        lineCount = lineCount + 1;
                        csvBuffer[lineCount] = {};
                        for i2, v2 in ipairs(contTbale) do
                            csvBuffer[lineCount][keyTable[i2]] = v2;
                        end
                    end
                end
            end
        end

        print("CsvUtil->>GetArrayData complete");
        return csvBuffer;
    else
        print("CsvUtil->>GetArrayData: csv data item less than 2");
        return nil, "csv data item less than 2";
    end
end

print("< CsvUtil > Load utils.CsvUtil.lua Success")

return _CsvUtil_;
