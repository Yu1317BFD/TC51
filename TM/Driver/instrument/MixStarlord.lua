print("< instrument.MixStarlord > Load MixStarlord.lua!!!!!!....")
local MixStarlord = {}

local MIX = require("instrument.MIX")

--[[
    function:   enableStarlordOutput
    des:        Audio005 CS5361 output audio sine waveform.
    param:      freq: int, [5~50000], unit Hz, output signal's frequency.
                vpp: float, [0~6504], unit mV, output signal's vpp.
    result:     string, "done", api execution successful.
    usage:
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixStarlord,MixStarlord_enableStarlordOutput,enableStarlordOutput,,,,MixStarlord.enableStarlordOutput,"{'freq':1000,'vpp':1000}",,,,,,,,
--]]
function MixStarlord.enableStarlordOutput(sequence)
    if not sequence.param1 then
        print("< MixStarlord.enableStarlordOutput: lack of param1 >")
        return false
    end
    local freq = sequence.param1.freq
    local vpp = sequence.param1.vpp
    if not freq or not vpp then
        error("< enableStarlordOutput : lack of param >")
    end

    local param = {}
    param = {freq, vpp}
    local result = MIX.sendRpcCmd("starlord.enable_output", param)
    return result
end

--[[
    function:   measureStarlord
    des:        Measure audio input signal, which captures data using CS5361.
    param:      channel:         string, ['left', 'right'], select input signal channel.
                scope:           string, ['2V', '20mV'], AD7175 measurement range.
                bandwidth_hz:    int/string, [42~48000], unit Hz, the signal bandwidth.
                                             In theory the bandwidth must smaller than half the sampling rate.
                                             eg, if sampling_rate = 192000, so bandwidth_hz  < 96000.
                                             The bandwidth must be greater than the frequency of the input signal.
                decimation_type: int, [1~255], default 0xFF, sample data decimation.
                                             decimation_type is 1 means not to decimate.
                                             The smaller the input frequency, the larger the value should be.
                sampling_rate:   int, [0~192000], default 48000, unit Hz, ADC sampling rate.
    result:     dict, {'vpp': value, 'freq': value, 'thd': value, 'thdn': value, 'rms': value, 'noisefloor': value}, measurement result.
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixStarlord,MixStarlord_measureStarlord,measureStarlord,,,,MixStarlord.measureStarlord,"{'channel':'right','scope':'2V','bandwidth':20000,'decimationType':255,'samplingRate':48000}",,,,,,,,
--]]
function MixStarlord.measureStarlord(sequence)
    if not sequence.param1 then
        print("< MixStarlord.measureStarlord: lack of param1 >")
        return false
    end

    local channel = sequence.param1.channel
    local scope = sequence.param1.scope
    local bandwidth = sequence.param1.bandwidth
    local decimationType = sequence.param1.decimationType or 0xFF
    local samplingRate = sequence.param1.samplingRate or 48000
    if not channel or not scope or not bandwidth then
        error("< enableStarlordOutput : lack of param >")
    end
    local param = {}
    param = {channel, scope, bandwidth, decimationType, samplingRate}
    local result = MIX.sendRpcCmd("starlord.measure", param)
    return result
end

function MixStarlord.enableStarlordUpload(sequence)
    local result = MIX.sendRpcCmd("starlord.enable_upload", nil)
    return result
end

function MixStarlord.disableStarlordUpload(sequence)
    local result = MIX.sendRpcCmd("starlord.disable_upload", nil)
    return result
end

print("< instrument.MixStarlord > Load MixStarlord.lua successful!!!!!!....")

return MixStarlord
