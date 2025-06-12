print("< functions.calibration > Load calibration.lua!!!!!!....")
local calibration = {}
local VERSION = "CAL_V1.0"
print("< functions.calibration > calibration script ver... :" .. VERSION)

local time_utils = require("utils.time_utils")
local MixEeprom = require("instrument.MixEeprom")
local MixEFS = require("instrument.MixEFS")
local CalibrationBase = require("CalibrationBase.CalibrationBase")
local CsvReport = require("CalibrationBase.CsvReport")
local DMM34470A = require("STDInstrument.DMM34470A")
local SG33500B = require("STDInstrument.SG33500B")
local EloadPLZ164WA = require("STDInstrument.EloadPLZ164WA")
local FileUtil = require("utils.FileUtil")

--------------------------------------------------------------
local sibEFS = MixEFS:new("SIB_BOARD")
local filename = "CYG685_SIB_QT\\"
local sibEeprom = MixEeprom:new("sib_eeprom")
local DMMDevice = nil
local WaveDevice = nil

---------------------- calibration ----------------------------
-- @@@@1.0 校准初始化函数 连接用到的硬件设备。
function calibration.connectAgilent(sequence)
    local ip = sequence.param1
    local ret = nil
    DMMDevice = DMM34470A:new("DMM34470A")
    ret = DMMDevice:open(ip .. ":5025")
    DMMDevice:reset()
    return ret
end

function calibration.disconnectAgilent()
    DMMDevice:close()
    return true
end

function calibration.connectWaveGenerator(sequence)
    local ip = sequence.param1
    local ret = nil
    WaveDevice = SG33500B:new("SG33500B")
    ret = WaveDevice:open(ip .. ":5025")
    WaveDevice:reset()
    return ret
end

function calibration.disconnectWaveGenerator()
    WaveDevice:close()
    return true
end

function calibration.eloadPLZ164WAContorl(sequence)
    local portName = sequence.param1
    eloadPLZ164WADevice = EloadPLZ164WA:new("PLZ164WA")
    if sequence.param2 == "CONNECT" then
        eloadPLZ164WADevice:open(portName)
        eloadPLZ164WADevice:updateSetting("9600,n,8,1")

    elseif sequence.param2 == "DISCONNECT" then
        eloadPLZ164WADevice:close()
    end
    return true
end

function calibration.outputWave(sequence)
    local slot = 1
    local func = "SIN"
    local freq = tostring(sequence.param1)
    local unit = "VPP"
    local value = tostring(sequence.param2)
    local offset = 0
    print("< calibration.outputWave > freq:" .. freq .. "; value:" .. value)
    WaveDevice:outPutConfig(slot, func, freq, unit, value, offset)
    return true
end

function calibration.checkCalEeprom(sequence)
    local calType = sequence.param1
    local gain, offset = sibEFS:readCalData(calType)
    local result = gain .. "&" .. offset
    return result
end

-- @@@@1.1 设置目标校准精度 精度格式为  标准值*(1±precision1/1000)±precision2
-- precision1 为千分比偏差值;precision2 为标准偏差, 注意！单位需与agilent读数值相同
-- 可通过API在test plan中修改
-- <<
-- calibration.SetCalPre(sequence)
-- sequence.param1:precision1
-- sequence.param2:precision2
-- >>
local precision1 = 1
local precision2 = 0

function calibration.setCalPre(sequence)
    if sequence.param1 then
        precision1 = tonumber(sequence.param1) or 0.1
        if sequence.param2 then
            precision2 = tonumber(sequence.param2) or 0
        end
        return precision1 .. "‰ & " .. precision2
    end
    return "--FAIL--param invalid"
end

---------------------- DAC calibration ----------------------------

function calibration.dacCal(sequence) -- param1 "ISNS_PP20V_CHG_IN"
    local calPoint = ""
    if sequence.param1 then
        calPoint = sequence.param1
    else
        error("calibration.dacCal: Lack of param1...")
    end
    local unit = sequence.unit
    local gain, offset = 1, 0
    local calNetInfo = sibEFS:getCalInfo(calPoint)
    local calType = calPoint
    local start = calNetInfo.start
    local stop = calNetInfo.stop
    local step = calNetInfo.step
    local calTab = {tonumber(start), tonumber(stop), tonumber(step)}

    local fixtureID = sibEFS:readPCBASN()
    print("fixtureID :" .. fixtureID)
    local filePath = CsvReport.mkdir(filename .. fixtureID, calType, nil, "DAC", unit, "cal", 1, 0)
    local dacAfterSet, agilentRead = nil, nil
    for fixtureSet = start, stop, step do
        local dacSet = fixtureSet
        dacAfterSet = fixtureSet
        -- @@@@1.2 根据具体项目情况设置Dac输出
        -- >>
        -- MixDac.dac1_setOutput({param1 = "A#" .. dacAfterSet})
        -- <<
        time_utils.delay(200)
        agilentRead = DMMDevice:measureValue("VAUTO", "mV")
        gain, offset = CalibrationBase.DacCalibration(filePath, calTab, dacSet, dacAfterSet, agilentRead, 1, 0,
                                                      precision1, precision2, "cal")
    end
    local ret =
        "Linear Fit DAC " .. tostring(start) .. "~" .. tostring(stop) .. unit .. " " .. calType .. " factor:," ..
            tostring(gain) .. ",offset:," .. tostring(offset) .. "\r\n"
    FileUtil.WriteFile(filePath, ret, "a")
    if gain > 1.2 or gain < 0.8 then
        ret = "--FAIL--ERROR factor, read str is:" .. gain .. "," .. offset
        gain, offset = 1.0, 0.0
        sibEFS:writeCalData(calPoint, gain, offset)
        return ret
    end

    sibEFS:writeCalData(calPoint, gain, offset)
    local readGain, readOffset = sibEFS:readCalData(calPoint)
    return tostring(readGain) .. "&" .. tostring(readOffset)
end

function calibration.dacCheck(sequence) -- param1 "ISNS_PP20V_CHG_IN"
    print("dacCheck  --- > precision1:" .. precision1 .. "; precision2:" .. precision2)
    local calPoint = ""
    if sequence.param1 then
        calPoint = sequence.param1
    else
        error("calibration.dacCal: Lack of param1...")
    end
    local unit = sequence.unit
    local calNetInfo = sibEFS:getCalInfo(calPoint)
    local calType = calPoint
    local start = calNetInfo.start
    local stop = calNetInfo.stop
    local step = calNetInfo.step
    local calTab = {tonumber(start), tonumber(stop), tonumber(step)}

    local fixtureID = sibEFS:readPCBASN()
    print("fixtureID :" .. fixtureID)
    local filePath = CsvReport.mkdir(filename .. fixtureID, calType, nil, "DAC", unit, "check", precision1, precision2)
    local result = nil

    local gain, offset = sibEFS:readCalData(calPoint)
    print("dacCheck read_eeprom gain:", gain)
    print("dacCheck read_eeprom offset:", offset)

    local dacSet, dacAfterSet, agilentRead = nil, nil, nil
    time_utils.delay(3000)
    for fixtureSet = start, stop, step do
        dacSet = tonumber(fixtureSet)
        dacAfterSet = dacSet * gain + offset
        -- @@@@1.2 根据具体项目情况设置Dac输出
        -- >>
        -- MixDac.dac1_setOutput({param1 = "A#" .. dacAfterSet})
        -- <<
        time_utils.delay(500)
        agilentRead = DMMDevice:measureValue("VAUTO", "mV")
        result = CalibrationBase.DacCalibration(filePath, calTab, dacSet, dacAfterSet, agilentRead, gain, offset,
                                                precision1, precision2, "check")
    end

    local calStr = "Linear Fit DAC " .. tostring(start) .. "~" .. tostring(stop) .. unit .. " " .. calType ..
                       " factor:," .. gain .. ",offset:," .. offset .. "\r\n"
    FileUtil.WriteFile(filePath, calStr, "a")

    return result
end

------------------------- ADC calibration ----------------------------

function calibration.adcCal(sequence) -- param1 "ISNS_PP20V_CHG_IN"
    local calPoint = ""
    if sequence.param1 then
        calPoint = sequence.param1
    else
        error("calibration.adcCal: Lack of param1...")
    end
    local unit = sequence.unit
    local gain, offset = 1, 0
    local calNetInfo = sibEFS:getCalInfo(calPoint)
    local calType = calPoint
    local start = calNetInfo.start
    local stop = calNetInfo.stop
    local step = calNetInfo.step
    local calTab = {tonumber(start), tonumber(stop), tonumber(step)}

    local fixtureID = sibEFS:readPCBASN()
    print("fixtureID :" .. fixtureID)
    local filePath = CsvReport.mkdir(filename .. fixtureID, calType, nil, "ADC", unit, "cal", 1, 0)

    local dacSet, adcRead, adcAfterRead, agilentRead = nil, nil, nil, nil
    for fixtureSet = start, stop, step do
        dacSet = fixtureSet
        -- @@@@1.2 根据具体项目情况设置Dac输出
        -- >>
        -- MixDac.dac1_setOutput({param1 = "A#" .. dacAfterSet})
        -- <<
        time_utils.delay(200)
        -- @@@@1.3 根据具体项目情况加ADC量电压函数
        -- >>
        -- adcRead = MixAdc.measureVolt({param1 = "PP_VBUS_SENSE"})
        -- <<
        adcAfterRead = adcRead
        time_utils.delay(50)
        agilentRead = DMMDevice:measureValue("VAUTO", "mV")
        gain, offset = CalibrationBase.AdcCalibration(filePath, calTab, dacSet, adcAfterRead, agilentRead, 1, 0,
                                                      precision1, precision2, "cal")
    end

    local ret =
        "Linear Fit ADC " .. tostring(start) .. "~" .. tostring(stop) .. unit .. " " .. calType .. " factor:," ..
            tostring(gain) .. ",offset:," .. tostring(offset) .. "\r\n"
    FileUtil.WriteFile(filePath, ret, "a")
    if gain > 1.2 or gain < 0.8 then
        ret = "--FAIL--ERROR factor, read str is:" .. gain .. "," .. offset
        gain, offset = 1.0, 0.0
        sibEFS:writeCalData(calPoint, gain, offset);
        return ret
    end

    sibEFS:writeCalData(calPoint, gain, offset);
    local readGain, readOffset = sibEFS:readCalData(calPoint)
    return tostring(readGain) .. "&" .. tostring(readOffset)
end

function calibration.adcCheck(sequence) -- param1 "ISNS_PP20V_CHG_IN"
    local calPoint = ""
    if sequence.param1 then
        calPoint = sequence.param1
    else
        error("calibration.adcCheck: Lack of param1...")
    end
    local unit = sequence.unit
    local calNetInfo = sibEFS:getCalInfo(calPoint)
    local calType = calPoint
    local start = calNetInfo.start
    local stop = calNetInfo.stop
    local step = calNetInfo.step
    local calTab = {tonumber(start), tonumber(stop), tonumber(step)}

    local fixtureID = sibEFS:readPCBASN()
    print("fixtureID :" .. fixtureID)
    local filePath = CsvReport.mkdir(filename .. fixtureID, calType, nil, "ADC", unit, "check", precision1, precision2)
    local result = nil

    local gain, offset = sibEFS:readCalData(calPoint, boardName)
    print("adcCheck read_eeprom gain:", gain)
    print("adcCheck read_eeprom offset:", offset)

    local dacSet, adcRead, adcAfterRead, agilentRead = nil, nil, nil, nil
    for fixtureSet = start, stop, step do
        dacSet = tonumber(fixtureSet)
        -- @@@@1.2 根据具体项目情况设置Dac输出
        -- >>
        -- MixDac.dac1_setOutput({param1 = "A#" .. dacAfterSet})
        -- <<
        time_utils.delay(200)
        -- @@@@1.3 根据具体项目情况加ADC量电压函数
        -- >>
        -- adcRead = MixAdc.measureVolt({param1 = "PP_VBUS_SENSE"})
        -- <<
        adcAfterRead = tonumber(adcRead) * tonumber(gain) + tonumber(offset)
        time_utils.delay(50)
        agilentRead = DMMDevice:measureValue("VAUTO", "mV")
        result = CalibrationBase.AdcCalibration(filePath, calTab, fixtureSet, adcAfterRead, agilentRead, gain, offset,
                                                precision1, precision2, "check")
    end
    local calStr = "Linear Fit ADC " .. tostring(start) .. "~" .. tostring(stop) .. unit .. " " .. calType ..
                       " factor:," .. gain .. ",offset:," .. offset .. "\r\n"
    FileUtil.WriteFile(filePath, calStr, "a")

    return result
end

return calibration
