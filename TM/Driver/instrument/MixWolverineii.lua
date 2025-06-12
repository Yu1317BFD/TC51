print("< instrument.MixWolverineii > Load MixWolverineii.lua!!!!!!....")
local MixWolverineii = {}

local MIX = require("instrument.MIX")

function MixWolverineii.resetW2(sequence)
    local result = MIX.sendRpcCmd("w2_module.reset", nil)
    return result
end

--[[
    function:   setW2MeasurePath
    des:        WolverineII set measure path.
    param:      channel:    string, ['100uA', '2mA', '5V', '5VCH2'], default '5V', set range for different channel.
    result:     string, "done", api execution successful.
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixWolverineii,MixWolverineii_setW2MeasurePath,setW2MeasurePath,,,,MixWolverineii.setW2MeasurePath,"5VCH2",,,,,,,,
--]]
function MixWolverineii.setW2MeasurePath(sequence)
    local param = sequence.param1
    if not param or #param == 0 then
        print("< instrument.MixWolverineii > w2_set_measure_path param is nil")
        return false
    end
    local result = MIX.sendRpcCmd("w2.set_measure_path", {param})
    return result
end

--[[
    function:   readW2MeasureValue
    des:        Read current average value. The returned value is calibrated if calibration mode is `cal`
    param:      sample_rate:    int, [5~250000], unit Hz, default 1000, set sampling rate of data acquisition, in SPS.
                count:          int, (>0), default 1, samples count taken for averaging.
    result:     int, value, measured value defined by set_measure_path()
                Voltage Channel always in mV
                Current Channel always in mA
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixWolverineii,MixWolverineii_readW2MeasureValue,readW2MeasureValue,,,,MixWolverineii.readW2MeasureValue,"{'sampleRate':1000,'count':8}",,,,,,,,

--]]
function MixWolverineii.readW2MeasureValue(sequence)
    local param = {}
    if not sequence.param1 then
        param = {1000, 1}
    else
        local sampleRate = sequence.param1.sampleRate or 1000
        local count = sequence.param1.count or 1
        param = {sampleRate, count}
    end

    local result = MIX.sendRpcCmd("w2.read_measure_value", param)
    return result
end

print("< instrument.MixWolverineii > Load MixWolverineii.lua successful!!!!!!....")

return MixWolverineii
