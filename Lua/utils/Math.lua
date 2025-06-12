print("< Math > Load utils.Math.lua....")
local _Math = {}

function _Math.Delta(data1, data2)
    return data1 - data2;
end

function _Math.Sum(dataTable)
    local sum = 0;
    for i, v in ipairs(dataTable) do
        sum = sum + tonumber(v);
    end
    return sum;
end

function _Math.Avg(t)
    if t == nil or #t == 0 then
        return nil
    end
    local sum = 0
    for k, v in pairs(t) do
        sum = sum + v
    end
    return sum / #t
end

function _Math.Mean(dataTable)
    local len = #dataTable;
    if len == 0 then
        return 0;
    end
    local sum = _Math.Sum(dataTable);
    return sum / len;
end

function _Math.MeanTrimNegative(dataTable)
    local len = #dataTable;
    if len == 0 then
        return 0;
    end

    local sum = 0;
    local cnt = 0;
    for i, v in ipairs(dataTable) do
        if tonumber(v) > 0 then
            sum = sum + tonumber(v);
            cnt = cnt + 1;
        end
    end

    if cnt > 0 then
        return sum / cnt;
    else
        return 0;
    end
end

function _Math.SumMean(dataTable)
    local sum = 0;
    local len = #dataTable;
    if len == 0 then
        return 0, 0;
    end
    for i, v in ipairs(dataTable) do
        sum = sum + tonumber(v);
    end
    return sum, sum / len;
end

function _Math.Max(dataTable)
    local max = -1 * math.huge;
    local index = 0;
    for i, v in ipairs(dataTable) do
        local temp = tonumber(v);
        if temp > max then
            max = temp;
            index = i;
        end
    end

    return max, index;
end

function _Math.Min(dataTable)
    local min = math.huge;
    local index = 0;
    for i, v in ipairs(dataTable) do
        local temp = tonumber(v);
        if temp < min then
            min = temp;
            index = i;
        end
    end

    return min, index;
end

function _Math.MeanMaxMin(dataTable)
    local len = #dataTable;
    if len == 0 then
        return 0;
    end
    local min = math.huge;
    local max = -1 * math.huge;
    local sum = 0;
    for i, v in ipairs(dataTable) do
        local temp = tonumber(v);
        sum = sum + temp;
        if temp < min then
            min = temp;
        end

        if temp > max then
            max = temp;
        end
    end

    return sum / len, max, min;
end

function _Math.Std(dataTable)
    local len = #dataTable;
    if len <= 1 then
        return 0;
    end

    local _mean = _Math.Mean(dataTable);

    local sum = 0;
    for i, v in ipairs(dataTable) do
        sum = sum + (v - _mean) ^ 2;
    end

    return math.sqrt(sum / (len - 1));
end

function _Math.TrimNumber(number, count)
    local cnt = count or 2;
    local dev = (10 ^ cnt)
    local trail = 0.5 / dev;
    return math.floor((number + trail) * dev) / dev;
end

-- print(_Math.TrimNumber(23.45448657,3))
local function TrimOnePulseData(PulseDataTable, removePre, removeLast)
    if removePre and #PulseDataTable > removePre then
        for i = 1, removePre do
            -- remove first n value
            table.remove(PulseDataTable, 1);
        end
    end

    if removeLast and #PulseDataTable > removeLast then
        for i = 1, removeLast do
            -- remove last n value
            table.remove(PulseDataTable);
        end
    end
end

function _Math.AnalysisPulseData(dataTable, removePre, removeLast, pulseNum, validNum, validPect)
    if dataTable == nil or type(dataTable) ~= "table" then
        return nil;
    end

    local pulse_num = pulseNum and tonumber(pulseNum);
    local _validNum = (validNum and tonumber(validNum)) or 15
    local _validPect = (validPect and tonumber(validPect)) or 0.93;
    local mean, max, min = _Math.MeanMaxMin(dataTable);
    local absMax = math.abs(max);
    local absMin = math.abs(min);
    local realAbsMax = (absMax > absMin and absMax) or absMin;
    local gradValue = realAbsMax * _validPect;
    local peak_table = {}
    local pulse_table = {}
    local value_string = ""
    local avg_value = 0;

    for i, v in ipairs(dataTable) do
        local TempVaule = tonumber(v);
        if TempVaule then
            if math.abs(TempVaule) >= gradValue then
                value_string = value_string .. "," .. tostring(TempVaule);
                pulse_table[#pulse_table + 1] = TempVaule;
            else
                if #pulse_table > _validNum then
                    TrimOnePulseData(pulse_table, removePre, removeLast);
                    local sum, mean = _Math.SumMean(pulse_table);
                    peak_table[#peak_table + 1] = mean;
                    -- print("_Math->>AnalysisPulseData: index:",i,#peak_table,"pulse_num:",#pulse_table,"avg_value:",mean)--,"raw data:",value_string)
                    if pulse_num and #peak_table >= pulse_num then
                        break
                    end
                end

                pulse_table = nil;
                pulse_table = {};
                value_string = "";
            end
        end
    end

    -- if #pulse_table > _validNum then
    -- 	TrimOnePulseData(pulse_table,removePre,removeLast);
    -- 	local sum,mean = _Math.SumMean(pulse_table);
    -- 	peak_table[#peak_table+1] = mean;
    -- 	print("_Math->>AnalysisPulseData: index:",#peak_table,"pulse_num:",#pulse_table,"avg_value:",mean)--,"raw data:",value_string)
    -- end

    if #peak_table == 0 then
        avg_value = _Math.Mean(pulse_table);
        peak_table[#peak_table + 1] = avg_value;
    else
        avg_value = _Math.Mean(peak_table);
    end
    return avg_value, peak_table;
end

function _Math.AnalysisPulseData_Ex(dataTable, removePre, removeLast, pulseNum, validNum, validPect)
    if dataTable == nil or type(dataTable) ~= "table" then
        return nil;
    end

    local pulse_num = pulseNum and tonumber(pulseNum);
    local _validNum = (validNum and tonumber(validNum)) or 15
    local _validPect = (validPect and tonumber(validPect)) or 0.93;
    local mean, max, min = _Math.MeanMaxMin(dataTable);
    -- local absMax = math.abs(max);
    -- local absMin = math.abs(min);
    local realAbsMax = max; -- (absMax > absMin and absMax) or absMin;
    local gradValue = realAbsMax * _validPect;
    local peak_table = {}
    local pulse_table = {}
    local value_string = ""
    local avg_value = 0;

    for i, v in ipairs(dataTable) do
        local TempVaule = tonumber(v);
        if TempVaule then
            if TempVaule >= gradValue then
                value_string = value_string .. "," .. tostring(TempVaule);
                pulse_table[#pulse_table + 1] = TempVaule;
            else
                if #pulse_table > _validNum then
                    TrimOnePulseData(pulse_table, removePre, removeLast);
                    local sum, mean = _Math.SumMean(pulse_table);
                    peak_table[#peak_table + 1] = mean;
                    -- print("_Math->>AnalysisPulseData_Ex: index:",i,#peak_table,"pulse_num:",#pulse_table,"avg_value:",mean)--,"raw data:",value_string)
                    if pulse_num and #peak_table >= pulse_num then
                        break
                    end
                end

                pulse_table = nil;
                pulse_table = {};
                value_string = "";
            end
        end
    end

    if #pulse_table > _validNum then
        TrimOnePulseData(pulse_table, removePre, removeLast);
        local sum, mean = _Math.SumMean(pulse_table);
        peak_table[#peak_table + 1] = mean;
        -- print("_Math->>AnalysisPulseData: index:",#peak_table,"pulse_num:",#pulse_table,"avg_value:",mean)--,"raw data:",value_string)
    end

    if #peak_table == 0 then
        avg_value = _Math.Mean(pulse_table);
        peak_table[#peak_table + 1] = avg_value;
    else
        avg_value = _Math.Mean(peak_table);
    end
    return avg_value, peak_table;
end

function _Math.RemoveMax(dataTable, cnt)
    for i = 1, cnt do
        local max, index = _Math.Max(dataTable)
        table.remove(dataTable, index);
    end
end

function _Math.RemoveMin(dataTable, cnt)
    for i = 1, cnt do
        local min, index = _Math.Min(dataTable)
        table.remove(dataTable, index);
    end
end

print("< Math > Load utils.Math.lua Success")
return _Math;
