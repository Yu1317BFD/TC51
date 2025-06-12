local CalibrationBase = {}
local FileUtil = require("utils.FileUtil")
local LinearFit = require("utils.LinearFit")
local result = nil
local get_result = "PASS"
local precision1, precision2 = nil, nil
local fixture_table = {}
local agilent_table = {}

-- filePath: log路径
-- calTab:	步进区间
-- setstep: 当前设值
-- adcvalue: 待校准测量值
-- agilentvalue: 实际测量值
-- calOrCheck:	cal/check
-- precision1,precision2: 千分之precision1，+/- precision2
function CalibrationBase.AdcCalibration(filePath, calTab, setstep, adcAfterValue, agilentvalue, factor, offset, precision1,
                                 precision2, calOrCheck)
    local result_max, result_min = nil, nil
    if not precision1 then
        precision1 = 1
    end
    if not precision2 then
        precision2 = 0
    end
    local _start, _end, _step = tonumber(calTab[1]), tonumber(calTab[2]), tonumber(calTab[3])
    if tonumber(setstep) == tonumber(_start) then
        fixture_table = {}
        agilent_table = {}
    end

    local adcBeforeValue = (adcAfterValue - offset) / factor
    print("Adc Measure value is->>>>>>>>>>>>>>>>>", tostring(adcBeforeValue))
    print("AdcAfterValue Measure value is->>>>>>>>>>>>>>>>>", tostring(adcAfterValue))
    print("Agilent Measure value is >>>>" .. tostring(agilentvalue))
    table.insert(agilent_table, agilentvalue)
    table.insert(fixture_table, adcBeforeValue);
    result = "PASS"
    local Precision_mil = ((adcAfterValue - agilentvalue) / agilentvalue) * 1000
    if calOrCheck == "check" then
        if tonumber(adcBeforeValue) > 0 then
            result_max = agilentvalue * (1 + precision1 / 1000) + tonumber(precision2)
            result_min = agilentvalue * (1 - precision1 / 1000) - tonumber(precision2)
        else
            result_max = agilentvalue * (1 - precision1 / 1000) + tonumber(precision2)
            result_min = agilentvalue * (1 + precision1 / 1000) - tonumber(precision2)
        end

        if result_max < tonumber(adcAfterValue) or result_min > tonumber(adcAfterValue) then -- negative value 
            result = "FAIL"
            get_result = result
        end
        FileUtil.WriteFile(filePath,
                           tostring(setstep) .. "," .. tostring(adcBeforeValue) .. "," .. tostring(adcAfterValue) .. "," ..
                               tostring(agilentvalue) .. "," .. tostring(adcAfterValue - agilentvalue) .. "," ..
                               tostring(Precision_mil) .. "," .. result_min .. "," .. result_max .. "," ..
                               tostring(result) .. "\n", "a")
    else
        FileUtil.WriteFile(filePath,
                           tostring(setstep) .. "," .. tostring(adcBeforeValue) .. "," .. tostring(adcAfterValue) .. "," ..
                               tostring(agilentvalue) .. "," .. tostring(adcAfterValue - agilentvalue) .. "," ..
                               tostring(Precision_mil) .. "\n", "a")
    end

    local lenAgilent = #agilent_table
    local targetLen = math.floor(math.abs((_end - _start) / _step)) + 1
    if targetLen == lenAgilent then
        if calOrCheck ~= "check" then
            local k, r = LinearFit.Linear_Fit(fixture_table, agilent_table)
            fixture_table = {}
            agilent_table = {}
            return k, r
        else
            fixture_table = {}
            agilent_table = {}
            if get_result == "FAIL" then
                get_result = "PASS"
                return "--FAIL--"
            else
                return "--PASS--"
            end
        end
    else
        return true
    end
end

function CalibrationBase.DacCalibration(filePath, calTab, setstep, dacAfterValue, agilentvalue, factor, offset, precision1,
                                 precision2, calOrCheck)
    local result_max, result_min = nil, nil
    if not precision1 then
        precision1 = 1
    end
    if not precision2 then
        precision2 = 0
    end
    local _start, _end, _step = tonumber(calTab[1]), tonumber(calTab[2]), tonumber(calTab[3])
    if tonumber(setstep) == _start then
        fixture_table = {}
        agilent_table = {}
    end

    print("Dac set value is->>>>>>>>>>>>>>>>>", tostring(setstep))
    print("AdcAfterValue Measure value is->>>>>>>>>>>>>>>>>", tostring(dacAfterValue))
    print("Agilent Measure value is >>>>" .. tostring(agilentvalue))
    table.insert(fixture_table, setstep);
    table.insert(agilent_table, agilentvalue)

    result = "PASS"
    local Precision_mil = ((setstep - agilentvalue) / agilentvalue) * 1000
    if calOrCheck == "check" then
        if tonumber(agilentvalue) > 0 then
            result_max = setstep * (1 + precision1 / 1000) + tonumber(precision2)
            result_min = setstep * (1 - precision1 / 1000) - tonumber(precision2)
        else
            result_max = setstep * (1 - precision1 / 1000) + tonumber(precision2)
            result_min = setstep * (1 + precision1 / 1000) - tonumber(precision2)
        end

        if result_max < tonumber(agilentvalue) or result_min > tonumber(agilentvalue) then
            result = "FAIL"
            get_result = result
        end
        FileUtil.WriteFile(filePath,
                           tostring(setstep) .. "," .. tostring(setstep) .. "," .. tostring(dacAfterValue) .. "," ..
                               tostring(agilentvalue) .. "," .. tostring(setstep - agilentvalue) .. "," ..
                               tostring(Precision_mil) .. "," .. result_min .. "," .. result_max .. "," ..
                               tostring(result) .. "\n", "a")
    else
        FileUtil.WriteFile(filePath,
                           tostring(setstep) .. "," .. tostring(setstep) .. "," .. tostring(dacAfterValue) .. "," ..
                               tostring(agilentvalue) .. "," .. tostring(setstep - agilentvalue) .. "," ..
                               tostring(Precision_mil) .. "\n", "a")
    end
    local lenAgilent = #agilent_table
    local targetLen = math.floor(math.abs((_end - _start) / _step)) + 1
    if targetLen == lenAgilent then
        if calOrCheck ~= "check" then
            local k, r = LinearFit.Linear_Fit(agilent_table, fixture_table)
            fixture_table = {}
            agilent_table = {}
            return k, r
        else
            fixture_table = {}
            agilent_table = {}
            if get_result == "FAIL" then
                get_result = "PASS";
                return "--FAIL--"
            else
                return "--PASS--"
            end
        end
    else
        return true
    end
end

-- Document: for MAC calibration
-- filePath: log路径
-- calTab:	电压设置level table
-- setstep: 要设置的电压level
-- adcvalue: 待校准测量值
-- agilentvalue: 实际测量值
-- calOrCheck:	cal/check
-- precision1,precision2: 千分之precision1，+/- precision2
local fixture_voltTable = {}
local agilent_voltTable = {}
function CalibrationBase.voltCalibration(filePath, calPoint, calTab, setstep, adcvalue, agilentvalue, factor, offset,
                                  precision1, precision2, calOrCheck)
    local result_max, result_min, adcAfterValue = nil, nil, nil
    if not precision1 then
        precision1 = 1
    end
    if not precision2 then
        precision2 = 0
    end
    local calVoltTableSize = 0
    for _, _ in pairs(calTab) do
        calVoltTableSize = calVoltTableSize + 1
    end

    local adcAfterValue = adcvalue * factor + offset
    print("Adc Measure value is->>>>>>>>>>>>>>>>>", tostring(adcvalue))
    print("AdcAfterValue Measure value is->>>>>>>>>>>>>>>>>", tostring(adcAfterValue))
    print("Agilent Measure value is >>>>" .. tostring(agilentvalue))
    table.insert(agilent_voltTable, agilentvalue)
    table.insert(fixture_voltTable, adcvalue);
    result = "PASS"
    local Precision_mil = ((adcAfterValue - agilentvalue) / agilentvalue) * 1000
    if calOrCheck == "check" then
        if tonumber(adcvalue) > 0 then
            result_max = agilentvalue * (1 + precision1 / 1000) + tonumber(precision2)
            result_min = agilentvalue * (1 - precision1 / 1000) - tonumber(precision2)
        else
            result_max = agilentvalue * (1 - precision1 / 1000) + tonumber(precision2)
            result_min = agilentvalue * (1 + precision1 / 1000) - tonumber(precision2)
        end

        if result_max < adcAfterValue or result_min > adcAfterValue then -- negative value 
            result = "FAIL"
            get_result = result
        end
        FileUtil.WriteFile(filePath,
                           calPoint .. "," .. tostring(setstep) .. "," .. tostring(adcvalue) .. "," ..
                               tostring(adcAfterValue) .. "," .. tostring(agilentvalue) .. "," ..
                               tostring(adcAfterValue - agilentvalue) .. "," .. tostring(Precision_mil) .. "," ..
                               result_min .. "," .. result_max .. "," .. tostring(result) .. "\n", "a")
    else
        if #agilent_voltTable ~= calVoltTableSize then
            FileUtil.WriteFile(filePath,
                               calPoint .. "," .. tostring(setstep) .. "," .. tostring(adcvalue) .. "," ..
                                   tostring(agilentvalue) .. "," .. tostring(adcAfterValue - agilentvalue) .. "," ..
                                   tostring(Precision_mil) .. "\n", "a")
        end
    end

    if #agilent_voltTable == calVoltTableSize then
        if calOrCheck ~= "check" then
            local k, r = LinearFit.Linear_Fit(fixture_voltTable, agilent_voltTable)
            FileUtil.WriteFile(filePath,
                               calPoint .. "," .. tostring(setstep) .. "," .. tostring(adcvalue) .. "," ..
                                   tostring(agilentvalue) .. "," .. tostring(adcAfterValue - agilentvalue) .. "," ..
                                   tostring(Precision_mil) .. "\n", "a")
            FileUtil.WriteFile(filePath,
                               calPoint .. ",gain:," .. tostring(k) .. ",offset:," .. tostring(r) .. "," .. "\n", "a")
            fixture_voltTable = {}
            agilent_voltTable = {}
            return k, r
        else
            fixture_voltTable = {}
            agilent_voltTable = {}
            if get_result == "FAIL" then
                get_result = "PASS"
                return "--FAIL--"
            else
                return "--PASS--"
            end
        end
    else
        return true
    end
end

return CalibrationBase
