local UnitUtil = require("utils.UnitUtil")
local TcpClient = require("console.TcpClient")
local SG33500B = TcpClient:inherit()
local time_utils = require("utils.time_utils")

function SG33500B:reset()
    self:writeString("*RST")
    self:writeString("*CLS")
end

function SG33500B:outPutConfig(slot, func, freq, unit, vaule, offset, load)
    --[[
	args:
		slot:	select channel
		func:	set waveform
		freq:	set frequence vaule
		unit:	set unit,for example VPP,VRMS or DBM
		vaule: 	set volt vaule 
		offset:	set offset vaule
		load:	set load vaule

	example:
		SOURCE1:FUNCTION SIN
		SOURCE1:FREQUENCY 1000
		SOURCE1:VOLT:UNIT VRMS
		SOURCE1:VOLT 0.5
		SOURCE1:VOLT:OFFSET 0
		OUTPUT1:LOAD 50
		OUTPUT1 ON
	]]
    if not slot then
        slot = 1
    end

    local setWaveformCmd = string.format("SOUR%d:FUNCTION %s", slot, func)
    self:sendReceive(setWaveformCmd, 3000)

    local setFreqVauleCmd = string.format("SOURCE%d:FREQUENCY %d", slot, freq)
    self:sendReceive(setFreqVauleCmd, 3000)

    local setOutPutUnitCmd = string.format("SOURCE%d:VOLT:UNIT %s", slot, unit)
    self:sendReceive(setOutPutUnitCmd, 3000)

    local setVoltVauleCmd = string.format("SOURCE%d:VOLT %.1f", slot, tonumber(vaule))
    self:sendReceive(setVoltVauleCmd, 3000)

    local setOffsetVauleCmd = string.format("SOURCE%d:VOLT:OFFSET %d", slot, offset)
    self:sendReceive(setOffsetVauleCmd, 3000)

    local setLoadVauleCmd = string.format("OUTPUT%d:LOAD %d", slot, load)
    self:sendReceive(setLoadVauleCmd, 3000)

    local setOnCmd = string.format("OUTPUT%d ON", slot)
    self:sendReceive(setOnCmd, 3000)
end

function SG33500B:_GENERATOR_Close_()
    self:close()
end

function SG33500B:_GENERATOR_Write_(str)
    return self:writeString(str)
end

function SG33500B:_GENERATOR_Read_()
    return self:readString()
end

function SG33500B:_GENERATOR_Set_Detect_String_(det)
    if (det) then
        self:setDetectString(det)
    end
    return true
end

function SG33500B:_GENERATOR_Wait_For_String_(timeout)
    local ret = self:waitForString(timeout)
    local errmsg = nil
    if (ret == -1) then
        errmsg = "connection disconnect"
    elseif (ret == -2) then
        errmsg = "Timeout"
    elseif (ret ~= 0) then
        errmsg = "Unknow Error occur _ARM_Wait_For_String_"
    end
    return ret, errmsg
end

function SG33500B:_Send_cmd_(cmd)
    self:writeString(cmd .. "\r\n")
    print("Generator cmd == " .. cmd)
    time_utils.delay(200)
    local ret = tostring(self:readString())
    print("Generator cmd read == " .. ret)
    return ret
end
function SG33500B:output_on(vpp, freq, offset)
    self:writeString("FUNC SIN")
    self:writeString("VOLT " .. vpp)
    self:writeString("VOLT:OFFSET " .. offset)
    self:writeString("FREQ " .. freq)
    self:writeString("OUTP ON")
    return "done"
end

function SG33500B:ch2_output_on(vpp, freq, offset, phsa)
    self:writeString("SOUR2:FUNC SIN")
    self:writeString("SOUR2:VOLT " .. vpp)
    self:writeString("SOUR2:PHAS " .. phsa)
    self:writeString("SOUR2:VOLT:OFFSET " .. offset)
    self:writeString("SOUR2:FREQ " .. freq)
    self:writeString("SOUR2:PHAS:SYNC")
    self:writeString("OUTP2 ON")
    return 'done'
end

function SG33500B:ch_output_on(vpp, freq, offset, ch, phsa)
    self:writeString("FUNC SIN")
    self:writeString("VOLT " .. vpp)
    self:writeString("PHAS " .. phsa)
    self:writeString("VOLT:OFFSET " .. offset)
    self:writeString("FREQ " .. freq)
    self:writeString("SOUR:PHAS:SYNC")
    self:writeString("OUTP ON")
end

function SG33500B:output_off()
    self:writeString("OUTP OFF")
end

return SG33500B
