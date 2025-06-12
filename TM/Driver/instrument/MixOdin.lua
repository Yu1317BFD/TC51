print("< instrument.MixOdin > Load MixOdin.lua!!!!!!....")
local MixOdin = {}

local MIX = require("instrument.MIX")

function MixOdin.resetOdin(sequence)
    local result = MIX.sendRpcCmd("odin.reset", nil)
    return result
end

--[[
    function:   outputOdinChannelConfig
    des:        Configure output channel.
                The set voltage and current_limit is calibrated if calibration mode is `cal`.
                The voltage is calibrated in mV and the current_limit is calibrated in mA.
    param:      channel: int, [1, 2], 1 mean the channel for 'battery', 2 mean the channel for 'charge'.
                voltage: float/int, [0~7500], unit is mV, the output voltage value. 0 effectively disables output.
                                                'battery' output range is 0~4500 mV,
                                                'charge' output range is 0~7500 mV.
                current_limit: float/int, [0~1000], unit is mA, default None, only supported for charge output.
    result:     dict, actual channel configuration. e.g. {"channel": "charge", "voltage": 5000, "current_limit": 1000}.
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixOdin,MixOdin_outputOdinChannelConfig,outputOdinChannelConfig,,,,MixOdin.outputOdinChannelConfig,"{'channel':1,'voltage':2,'currentLimit':1000}",,,,,,,,

--]]
function MixOdin.outputOdinChannelConfig(sequence)
    if not sequence.param1 then
        print("< MixOdin.outputOdinChannelConfig lack of param1 >")
        return false
    end

    local channel = sequence.param1.channel
    local voltage = sequence.param1.voltage
    local currentLimit = sequence.param1.currentLimit

    if not channel or not voltage or not currentLimit then
        error("< outputOdinChannelConfig : lack of param >")
    end

    local param = {}
    param = {channel, voltage, currentLimit}
    local result = MIX.sendRpcCmd("odin.configure_output_channel", param)
    return result
end

--[[
    function:   inputOdinChannelConfig
    des:        Configure input channel.
    param:      channel: int, [1, 2], 1 mean the channel for 'voltage', 2 mean the channel for 'current'.
                type: string, ['battery', 'charge'], types are supported.
                sample_rate: float, [5~250000], unit is Hz, adc measure sampling rate, which not continuouse, please refer ad7175 datasheet.
                max_range: int, [1, 1000], unit is mA,  maximum range of current, only supported for 'current' of 'battery'
    result:     dict, actual channel configuration.
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixOdin,MixOdin_inputOdinChannelConfig,inputOdinChannelConfig,,,,MixOdin.inputOdinChannelConfig,"{'channel':1,'type':'battery','sampleRate':1000,'maxRange':1000}",,,,,,,,
--]]
function MixOdin.inputOdinChannelConfig(sequence)
    if not sequence.param1 then
        print("< MixOdin.inputOdinChannelConfig lack of param1 >")
        return false
    end

    local channel = sequence.param1.channel
    local type = sequence.param1.type
    local sampleRate = sequence.param1.sampleRate
    local maxRange = sequence.param1.maxRange

    if not channel or not type or not sampleRate or not maxRange then
        error("< inputOdinChannelConfig : lack of param >")
    end

    local param = {}
    param = {channel, type, sampleRate, maxRange}
    local result = MIX.sendRpcCmd("odin.configure_input_channel", param)
    return result
end

--[[
    function:   readOdin
    des:        Reads the specified number of samples from each channel.
                Values read are in mV or mA, which is determined by DRI.
                The returned value is calibrated if calibration mode is `cal`. The data read back from the voltage channel
                is calibrated in mV. The data read back in the current channel is calibrated in uA when max_range is 1,
                and it is calibrated in mA when max_range is 1000.
    param:      channels: int, [1, 2], 1 mean the channel for 'voltage', 2 mean the channel for 'current'.
                samples_per_channel: int, (>=1), default 1, the number of samples to read from each channel.
                timeout: float, (>=0), default 10.0, the maximum duration the acquisition can take, in seconds, before returning an exception.
    result:     list, [value1, ..., valueN], measured value defined by configure_input_channel()
                voltage channel always in mV
                current channel always in mA
    usage:      
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixOdin,MixOdin_readOdin,readOdin,,,,MixOdin.readOdin,"{'channel':1,'samplePerChannel':1,'timeout':10}",,,,,,,,

                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixOdin,MixOdin_readOdin,readOdin,,,,MixOdin.readOdin,"{'channel':1}",,,,,,,,

--]]

function MixOdin.readOdin(sequence)
    if not sequence.param1 then
        print("< MixOdin.readOdin lack of param1 >")
        return false
    end

    local channel = sequence.param1.channel
    local samplePerChannel = sequence.param1.samplePerChannel or 1
    local timeout = sequence.param1.timeout or 10.0

    if not channel then
        error("< readOdin : lack of param >")
    end

    local param = {}
    param = {channel, samplePerChannel, timeout}
    local result = MIX.sendRpcCmd("odin.read", param)
    return result
end

--[[
    function:   measureOdinValue
    des:        Read current average value. The returned value is calibrated if calibration mode is `cal`
    param:      sample_rate:    int, [5~250000], unit Hz, default 1000, set sampling rate of data acquisition, in SPS.
                count:          int, (>0), default 1, samples count taken for averaging.
    result:     int, value, measured value defined by set_measure_path()
                Voltage Channel always in mV
                Current Channel always in mA
    usage:
                TESTNAME,SUBTESTNAME,SUBSUBTESTNAME,UNIT,LOW,HIGH,FUNCTION,PARAM1,PARAM2,KEY,VAL,FAIL_COUNT,TIMEOUT,RETEST_POLICY,DESCRIPTION,HIDDEN
                MixOdin,MixOdin_measureOdinValue,measureOdinValue,,,,MixOdin.measureOdinValue,"{'sampleRate':1000,'count':1}",,,,,,,,
--]]

function MixOdin.measureOdinValue(sequence)
    if not sequence.param1 then
        print("< MixOdin.measureOdinValue lack of param1 >")
        return false
    end

    local sampleRate = sequence.param1.sampleRate or 1000
    local count = sequence.param1.count or 1

    local param = {}
    param = {sampleRate, count}

    local result = MIX.sendRpcCmd("odin.read_measure_value", param)
    return result
end

print("< instrument.MixOdin > Load MixOdin.lua successful!!!!!!....")

return MixOdin
