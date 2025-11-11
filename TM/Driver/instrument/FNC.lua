print("< FNC > Load instrument.FNC.lua....")
local FNC = {}
local DeviceName = "FNC_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
local parse_module = require("module.parse_module")
local uuid = require("utils.uuid")
local time_utils = require("utils.time_utils")
local TMSync = require("TestContext.TMSync")
local TMPlugin = require("TestContext.TMPlugin")
local sequence_utils = require("utils.sequence_utils")
local tc = require("TestContext.TestContext");
local stationStage = tc:GetStationStage();
local json = require("dkjson");
local common = require("utils.common")
local commonPy = require("utils.common_python")
local MATH = require("functions.Math")

local deviceName = "DMM34470A_deviceName"
local dmm = require("instrument.DMM34470A"):new("DMM34470A_deviceName")
-- dmm:open(CONFIG.INS_ADDR[deviceName])

local arm = require("instrument.ARMCore")

-- local isModule = require("utils.visaClient")

local fncObj = ZmqDevice:new("dutSerial", "serial")


-- visaSocket:_startServer()
-- time_utils.delay(1000)
-- visaSocket:_startPyVisaClient()
-- arm.ResetIO()
-- visaSocket:_getVisaDevice()
-- visaSocket:_getVisaDevice()
-- FNC.visaSocket = visaSocket
local scaner
local clkMin = 0
local clkMax = 0
local SN = ""
local dutRet = "" 
local Iind1 = nil
local Iind2 = nil 





function FNC.open(sequence)
	local port = "COM12"
	if sequence and sequence.param1 then
		port = sequence.param1
	end
	if sequence and sequence.param2 then
		setting = sequence.param2
	end
    print("====================================================>>>")
    print("       Opening FNC Port            ");
    print("fnc Device : ", fncObj);
    fncObj:setDetectString("CMD OK");
    fncObj:setTerminalString("\r")
    fncObj:setSerialPort(setting or "19200,n,8,1")
    time_utils.delay(1000)
    if fncObj:isOpen() then
    	return true
    end
    if fncObj:open(tostring(port)) then
        return true;
    else
        print("       Opening fnc Core Board fail           ");
        return false;
    end
	return true
end



function FNC.setSN(sequence)
	if sequence and sequence.param1 then
		SN = sequence.param1
		print("SN: "..SN)
		return SN
	end
	return false
end

function FNC.getDutSN(sequence)
	return SN
end



function FNC.getSNbyScaner(sequence)
	-- SN = (TMSync.GetDutSn({param1="SN1"})):gsub("%s","")
	SN = commonPy.getScanBarcode(30000)
	return SN
end


function FNC.close()
    print("====================================================>>>")
    print("FNC Name is: ", DeviceName);
    if fncObj:isOpen() then
    	fncObj:close();
    end
    -- fncObj:delete();
    print("<<<====================================================")
    return true;
end


function FNC.sendCmd(sequence)
	local cmd = sequence.param1
	local timeout = sequence.param2 and tonumber(sequence.param2) or 5000
    local response = fncObj:sendReceive(cmd, timeout)
    return response
end


function FNC.checkSum(sequence)
	local cmd = "$cksm"
	local response = nil
	for i = 1,10 do
		response = fncObj:sendReceive(cmd, 1000)
		if string.find(response,"0x") then
			break
		end
	end
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		local sum = string.match(response,"CHKSUM: (.-)\n")
		return string.gsub(sum,"\r"," ")
	end
	return true
end


function FNC.form(sequence)
	local cmd = "$form"
	if sequence and sequence.param1 then
		local T,S,D = string.match(sequence.param1,"(%d);(%d);(%d);")
		cmd = cmd..","..tostring(T)..","..tostring(S)..","..tostring(D)
	else
		cmd = cmd.."?"
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	end
	response = string.gsub(response,"\n"," ")
	response = string.gsub(response,"\r"," ")
	return response
end

function FNC.setting(sequence)
	local cmd = sequence.param1
	if sequence and sequence.param2 then
		for v in string.gmatch(sequence.param2,"(%d-);") do
        	cmd = cmd..","..tostring(v)
    	end
	end
	local response = fncObj:sendReceive(cmd, 1000)
	for i = 1,3 do
		if string.find(response,"OK") then
			break
		else
			response = fncObj:sendReceive(cmd, 1000)
		end
	end
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n"," ")
		response = string.gsub(response,"\r"," ")
		dutRet = response
		return response
	end
	return false
end

function FNC.hwds(sequence)
	local cmd = sequence.param1
	fncObj:writeString(cmd,1000)
	time_utils.delay(3000)
	fncObj:clearBuffer()
	return true
end


function FNC.colr(sequence)
	local cmd = "$colr,"
	if sequence and sequence.param2 then
		SN = sequence.param2
	end
	cmd = cmd..SN
	local response = fncObj:sendReceive(cmd, 1000)
	time_utils.delay(100)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end


function FNC.setAlms(sequence)
	local cmd = sequence.param1..","
	local setting = tostring(sequence.param2)..",00,00,0"
	cmd = cmd..setting
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end


local productLine = ""
local swVersion = ""
local calFactor = ""
local confSetting = ""


function FNC.readMeterMsg(sequence)
    local cmd = "$colq"
    local response = fncObj:sendReceive(cmd, 1000)
    
    -- 检查响应是否有效
    if not response or response == "" then
        return nil, "设备无响应"
    end
    
    -- 按行分割响应内容
    local lines = {}
    for line in response:gmatch("([^\r\n]+)") do
        table.insert(lines, line)
    end
    
    -- 检查行数是否足够
    if #lines < 8 then
        return nil, "响应格式无效：行数不足"
    end
    
    -- 1. 序列号 (首行)
    local serial_number = lines[1]
    
    -- 2. 软件版本和葡萄糖校准因子 (第二行)
    local version_part = lines[2]
    swVersion, calFactor = version_part:match("([^%-]+)%-([^%-]+)")
    if not swVersion then
        return nil, "无效的软件版本格式"
    end
    
    -- 3. 日期时间 (第三行)
    local datetime = lines[3]
    local key = ""
    if sequence.param1 then
    	key = sequence.param1
    else
    	return false
    end

    if key == "swVersion" then
    	return swVersion
    elseif key == "datetime" then
    	return datetime
    elseif key == "calFactor" then
    	return calFactor
    elseif key == "sn" then
    	return serial_number
    end

    
    -- 4. 配置设置 (第四行)
    -- local config_line = lines[4]
    -- local config_parts = config_line:match("CalCode=%s*([%d,]+)")
    -- if not config_parts then
    --     return nil, "无效的配置设置格式"
    -- end
    -- local config_calcode, config_glucose = config_parts:match("(%d+),(%d+)")
    
    -- -- 5. 血糖测量计数 (倒数第三行)
    -- local count_line = lines[#lines-1]  -- 倒数第三行(00104)
    -- local measurement_count = tonumber(count_line)
    -- print("sn",serial_number)
    -- print("swVersion",swVersion)
    -- print("calFactor",calFactor)
    -- print("datetime", datetime)
    -- print("config_calcode",config_calcode)
    -- print("config_glucose", config_glucose)
    -- print("measurement_count", measurement_count)
    return false
end


function FNC.readAlms(sequence)
	local cmd = sequence.param1
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n"," ")
		response = string.gsub(response,"\r"," ")
		-- response = string.gsub(response,","," ")
		-- print(string.gsub(response,"\n"," "))
		return "\""..response.."\""
		-- if response == "01, 00:00, 00 02, 00:00, 00 03, 00:00, 00 04, 00:00, 00 CMD OK " then
		-- 	return response
		-- else
		-- 	return false
		-- end
	end
	return false
end

local extraSec = ""
function FNC.setTime(sequence)
    local now_time = time_utils.get_format_time_string_ms("yyyy-MM-dd HH:mm:ss")
    -- print("now", now_time)
    local year_full, month, day, hour, minute, sec = now_time:match(
        "^(%d%d%d%d)%-(%d%d)%-(%d%d) (%d%d):(%d%d):(%d%d)$"
    )
    -- 提取年份最后两位
    local year_short = year_full:sub(-2)
    extraSec = tonumber(sec)
    -- -- 构造命令字符串
    local cmd = string.format("$tim,%s,%s,%s,%s,%s\r",
        month,
        day,
        year_short,
        hour,
        minute)
    print("cmd",cmd)
    local response = fncObj:sendReceive(cmd, 1000)
    for i = 1,3 do
	    if string.find(response, "CMD OK") then
	        return true
	    end
	    response = fncObj:sendReceive(cmd, 1000)
	end
    return false
end

local VDAC0_nom = nil
local VDAC1_C_nom = nil
local VWRK_IN_nom = nil

local DAC0 = nil 
local DAC1_C = nil 
local DAC1_B = nil 

local VBias = nil 
local VWRK_IN = nil 
local TS_Bias = nil
local VBias_cal = nil

local VCCmfg = nil 

local VW_40 = nil 
local VW_138 = nil
local VTS_DIV = nil 

function FNC.measureDAC(sequence)
	local DACSlot = sequence.param1
	if string.find(DACSlot, "MEAS_IND1_1K") then
		arm.SetIO({param1="MEAS_IND1_1K",param2=nil})
		-- arm.SetIO({param1="IND1_23uA",param2="CONNECT"})
		time_utils.delay(100)
		local value = dmm:measureRes("4line","1e4")
		-- arm.SetIO({param1="IND1_23uA",param2="DISCONNECT"})
		return value
	elseif string.find(DACSlot, "MEAS_IND2_1K") then
		arm.SetIO({param1="MEAS_IND2_1K",param2=nil})
		-- arm.SetIO({param1="IND2_23uA",param2="CONNECT"})
		time_utils.delay(100)
		local value = dmm:measureRes("4line","1e4")
		dmm:measureValue("VAUTO", "mV", "DC")
		-- arm.SetIO({param1="IND2_23uA",param2="DISCONNECT"})
		return value
	end
	arm.SetIO({param1=DACSlot,param2=nil})
	local value = dmm:measureValue("VAUTO", "mV", "DC")
	if sequence.param2 == "VW_40" then
		VW_40 = value/1000
		return VW_40
	elseif  sequence.param2 == "VW_138" then
		VW_138 = value/1000
		return VW_138
	elseif  sequence.param2 == "VTS_DIV" then
		VTS_DIV = math.abs(value/1000)
		return VTS_DIV
	end
	if string.find(DACSlot,"DAC0") and sequence.param2 == "VBias" then
		VBias = value/1000
		return VBias
	end
	if string.find(DACSlot,"WRK") and sequence.param2 == "VWRK_IN" then
		VWRK_IN = value/1000
		return VWRK_IN
	end
	if string.find(DACSlot,"DAC1") and sequence.param2 == "TS_Bias" then
		TS_Bias = value/1000
		return TS_Bias
	end
	if string.find(DACSlot, "DAC0") and sequence.param2 == "VBias_cal" then
		VBias_cal = value/1000
		for i = 1,10 do
			if tonumber(VBias_cal) < 0.01 then
				FNC.setting({param1="$calf",param2="1;"})
				value = dmm:measureValue("VAUTO", "mV", "DC")
			else
				break
			end
		end
		return VBias_cal
	end
	if sequence.param2 and sequence.param2 == "MEAS_ONLY" then
		return value
	end
	if string.find(DACSlot,"MEAS_VDAC1") then
		VDAC1_C_nom = value/1000
		DAC1_C = 0.6/(VDAC1_C_nom/1629)
		DAC1_C = math.floor(DAC1_C + 0.5)
		print("DDDDDDDDDDDDDDDDDbuger  DAC1_C get: "..DAC1_C)
		return DAC1_C
	elseif string.find(DACSlot,"MEAS_VDAC0") then
		VDAC0_nom = value/1000
		DAC0 = 0.377/(VDAC0_nom/1287)
		DAC0 = math.floor(DAC0 + 0.5)
		print("DDDDDDDDDDDDDDDDDbuger  DAC0 get: "..DAC0)
		return DAC0
	elseif string.find(DACSlot,"MEAS_OA1_WRK") then
		VWRK_IN_nom = value/1000
		DAC1_B = 0.477/(VWRK_IN_nom/1628)
		DAC1_B = math.floor(DAC1_B + 0.5)
		print("DDDDDDDDDDDDDDDDDbuger  DAC1_B get: "..DAC1_B)
		return DAC1_B
	elseif string.find(DACSlot, "MEAS_VCCmfg") then
		VCCmfg = value/1000
		return VCCmfg
	else
		print("UNKNOWN ITEM")
		return false
	end
	return value
end


function FNC.biasOffset(sequence)
	if sequence.param1 == "Bias" then
		return VWRK_IN-VBias
	end
end


-- function FNC.setCalFactor(sequence)




-- local DAC0 = nil 
-- local DAC1_C = nil 
-- local DAC1_B = nil 


function FNC.setCalFactor(sequence)
	local cmd = "$vbias,"..DAC0..","..DAC1_B..","..DAC1_C
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n"," ")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end



function FNC.vbias(sequence)
    local cmd = ""
	if sequence.param1 and sequence.param1 ~= "?" then
        for v in string.gmatch(sequence.param1,"(%d-);") do
        	cmd = cmd..","..tostring(v)
    	end
    elseif sequence.param2 == "DAC1_C" then
    	print(DAC0)
    	print(DAC1_C)
        cmd = string.format("$vbias,%d,%d,%d", DAC0, math.floor(DAC1_C + 0.5), math.floor(DAC1_C + 0.5))
    elseif sequence.param2 == "DAC1_B" then
        cmd = string.format("$vbias,%d,%d,%d", DAC0, DAC1_B, DAC1_B)
    -- elseif sequence.param1 == "ORI" then
    -- 	cmd = string.format("$vbias,%d,%d,%d", DAC0, DAC1_B, DAC1_C)
    else
        local cmd = "$vbias?"
        local response = fncObj:sendReceive(cmd, 1000)
        response = string.gsub(response,"\n"," ")
		response = string.gsub(response,"\r"," ")
        return response
    end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n"," ")
		response = string.gsub(response,"\r"," ")
		-- if sequence.param2 then
        -- 	print("################QQQQQQQQQQQQQQQQ!#################")
        -- 	local key = sequence.param2
        -- 	if key == "DAC0" then
        -- 		DAC0 = string.match(response,"VBIAS%=  (%d-)%, %d-%, %d-.-")
        -- 		return DAC0
        -- 	elseif key == "DAC1_C" then
        -- 		DAC1_C = string.match(response,"VBIAS%=  %d-%, %d-%, (%d+).-")
        -- 		return DAC1_C
        -- 	else
        -- 		DAC1_B = string.match(response,"VBIAS%=  %d-%, (%d-)%, %d-.-")
        -- 		return DAC1_B
        -- 	end
        -- end
        -- response = string.gsub(response,"\n"," ")
		-- response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end






function FNC.confirm(sequence)
	fncObj:setTerminalString("\r")
	fncObj:setDetectString("!");
	fncObj:clearBuffer()
	local cmd = "$"
	local response = fncObj:sendReceive(cmd, 1000)
	for i = 1,10 do 
		if response == "" then
			time_utils.delay(100)
			print("got nil from FNC, try again, times: "..i)
			response = fncObj:sendReceive(cmd, 1000)
		else
			fncObj:setDetectString("CMD OK");
			return true
		end
	end
	return false
end

local MEAS_2V5 = nil
function FNC.meas2V5(sequence)
	arm.SetIO({param1="MEAS_2V5",param2=nil})
	local value = dmm:measureValue("VAUTO", "mV", "DC")
	MEAS_2V5 = value/1000
	return MEAS_2V5
end




function FNC.Iind(sequence)
	local RES = sequence.param1
	local result = 1e6*((MEAS_2V5 - VDAC0_nom)/(90000+RES))
	if sequence.param2 == "Iind1" then
		Iind1 = result
	elseif sequence.param2 == "Iind2" then
		Iind2 = result
	end
	return result
end


local Ihi = nil
function FNC.Ihi(sequence)
	Ihi = (VWRK_IN/4700)*1e6
	Ihi = string.format("%.3f", Ihi)
	return Ihi
end

local CI1_offset = nil 
local CI2_offset = nil  
local CW_offset  = nil 
local CI1_22 = nil 
local CI2_22 = nil 
local CW_100 = nil 
local CW_40 = nil 
local CW_138 = nil 
local CVCCmfg = nil 
local NA7os = nil 
local adcValues = {}  -- 用于存储ADC值的字典


local function matchAdcDict(cmd)
	dutRet = fncObj:sendReceive(cmd, 3000)  -- 330ms 超时等待，实际超时处理需完善
	local index = 0
	for number in dutRet:gmatch("%d+") do
	    local key = "A" .. index  -- 生成键名 A0, A1, ..., A7
	    adcValues[key] = tonumber(number)/10
	    index = index + 1
	end
	return adcValues
end

function FNC.cala(sequence)
	local cmd = "$cala,"..sequence.param1
	if sequence.param2 == nil then
		matchAdcDict(cmd)
	end
	-- print(response)
	-- -- 解析响应，提取 A0 - A7 的值
	-- local adcValues = {}
	-- -- ADC= 401843,50096,365368,325677,401844,293770,431962,327471
	-- local A0, A1, A2, A3, A4, A5, A6, A7 = response:match("ADC%= (%d+)%,(%d+)%,(%d+)%,(%d+)%,(%d+)%,(%d+)%,(%d+)%,(%d+)%.-")
	-- adcValues.A0 = tonumber(A0)/10
	-- adcValues.A1 = tonumber(A1)/10
	-- adcValues.A2 = tonumber(A2)/10
	-- adcValues.A3 = tonumber(A3)/10
	-- adcValues.A4 = tonumber(A4)/10
	-- adcValues.A5 = tonumber(A5)/10
	-- adcValues.A6 = tonumber(A6)/10
	-- adcValues.A7 = tonumber(A7)/10
	

	-- 使用模式匹配提取所有数字
	if sequence.param2 == "CI1_offset" then
		CI1_offset = adcValues.A0
		return CI1_offset
	elseif sequence.param2 == "CI1_22" then
		 CI1_22 = adcValues.A0
		 return CI1_22
	elseif sequence.param2 == "CI2_offset" then
		CI2_offset = adcValues.A4
		return CI2_offset
	elseif sequence.param2 == "CI2_22" then
		CI2_22 = adcValues.A4
		return CI2_22
	elseif sequence.param2 == "CW_offset" then
		CW_offset = math.floor(adcValues.A1 + 0.5)
		return CW_offset
	elseif sequence.param2 == "CW_100" then
		CW_100 = math.floor(adcValues.A1 + 0.5)
		return CW_100
	elseif sequence.param2 == "CVCCmfg" then
		CVCCmfg = adcValues.A5
		return CVCCmfg
	elseif sequence.param2 == "CW_138" then
		matchAdcDict(cmd)
		CW_138 = adcValues.A1
		return CW_138
	elseif sequence.param2 == "CW_40" then
		matchAdcDict(cmd)
		CW_40 = adcValues.A1
		return CW_40
	elseif sequence.param2 == "NA7os" then
		NA7os = math.floor(adcValues.A7 + 0.5)
		return NA7os
	else
		dutRet = string.gsub(dutRet,"\n"," ")
		dutRet = string.gsub(dutRet,"\r"," ")
		return dutRet
	end
	return false
end

local MVbatt = nil
local Mad_ts = nil
local MTS = nil
local MWH = nil
local Mi1 = nil  
local Mi2 = nil  
-- local vbat_low = 2.80
-- local vbat_dead = 2.70
-- local Vcc_max = 3.50
-- local Vcc_min = 2.65
function FNC.measSlope(sequence)
	if sequence.param1 == "Iind1" then
		Mi1 = math.floor(1000000 * (Iind1 / (CI1_22 - CI1_offset)) + 0.5)
		print(Iind1)
		print(CI1_22)
		print(CI1_offset)
		print(Mi1)
		return Mi1
	elseif sequence.param1 == "Iind2" then
		Mi2 = math.floor(1000000 * (Iind2 / (CI2_22 - CI2_offset)) + 0.5)
		print(Iind2)
		print(CI2_22)
		print(CI2_offset)
		print(Mi1)
		return Mi2
	elseif sequence.param1 == "Ihi" then
		MWH = math.floor(1000000 * (Ihi / (CW_100 - CW_offset)) + 0.5)
		print(Ihi)
		print(CW_100)
		print(CW_offset)
		print(MWH)
		return MWH
	elseif sequence.param1 == "MVbatt" then
		MVbatt = math.floor(1e8 * (VCCmfg / CVCCmfg) + 0.5)
		return MVbatt
	elseif sequence.param1 == "Mad_ts" then
		Mad_ts = (VW_138-VW_40)/(CW_138-CW_40)
		return Mad_ts
	elseif sequence.param1 == "MTS" then
		MTS = math.abs(10000*(65535*Mad_ts)/VTS_DIV)
		MTS = string.format("%.3f", MTS)
		return MTS
	end
	return false
end


local Clowbatt = nil -- calv A
local Cdeadbatt = nil -- calv B
local CVccmax = nil -- calv C
local CVccmin = nil -- calv D

function FNC.calWithMvbatt(sequence)
	local limitConf = 	{
		 vbat_low = 2.80,
		 vbat_dead = 2.70,
		 Vcc_max = 3.50,
		 Vcc_min = 2.65
	}
	if sequence.param1 == "Clowbatt" then
		Clowbatt = math.floor(1e8 * (limitConf["vbat_low"] / MVbatt) + 0.5)
		return Clowbatt
	elseif sequence.param1 == "Cdeadbatt" then
		Cdeadbatt = math.floor(1e8 * (limitConf["vbat_dead"] / MVbatt) + 0.5)
		return Cdeadbatt
	elseif sequence.param1 == "CVcc_max" then
		CVccmax = math.floor(1e8 * (limitConf["Vcc_max"] / MVbatt) + 0.5)
		return CVccmax
	elseif sequence.param1 == "CVcc_min" then
		CVccmin = math.floor(1e8 * (limitConf["Vcc_min"] / MVbatt) + 0.5)
		return CVccmin
	else
		error("UNKNOWN ITEM")
	end
	return false
end



function FNC.NA70s(sequence)
    -- 7.10.14.10.1 获取 NA7os 值
    local cmd = "$cala,8"
    local NA7os = fncObj:sendReceive(cmd, 1000) -- 发送命令并获取响应
    NA7os = string.gsub(response,"\n","")
	NA7os = string.gsub(response,"\r"," ")
    return NA7os
end


function FNC.conf(sequence)
	local cmd = "$conf?"
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end

function FNC.cona(sequence)
	local cmd = "$cona?"
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end



function FNC.calw(sequence)
	local cmd = "$calw"
	if sequence.param1 == "?" then
		cmd = "$calw?"
	else
		local MWH099 = math.floor(0.99*MWH + 0.5)
		local MWH101 = math.floor(1.01*MWH + 0.5)
		local minOffset =  math.floor(CW_offset-1092 + 0.5)
		local maxOffset =  math.floor(CW_offset+1092 + 0.5)

		cmd =  cmd..","..MWH..","..CW_offset..","..MWH099..","..MWH101..","..minOffset..","..maxOffset..",".."0"
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end



function FNC.cali(sequence)
	local cmd = "$cali"
	if sequence.param1 == "?" then
		cmd = "$cali?"
	else
		CI1_offset = math.floor(CI1_offset+0.5)
		CI2_offset = math.floor(CI2_offset+0.5)
		local minOffset =  (CI1_offset < CI2_offset) and CI1_offset or CI2_offset
		minOffset = minOffset - 1092
		local maxOffset =  (CI1_offset > CI2_offset) and CI1_offset or CI2_offset
		maxOffset = maxOffset + 1092

		cmd =  cmd..","..Mi1..","..Mi2..","..CI1_offset..","..CI2_offset..","..minOffset..","..maxOffset
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end


function FNC.calv(sequence)
	local cmd = "$calv"
	if sequence.param1 == "?" then
		cmd = "$calv?"
	else
		cmd =  cmd..","..Clowbatt..","..Cdeadbatt..","..CVccmax..","..CVccmin..","..MVbatt
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end

function FNC.calt(sequence)
	local cmd = "$calt"
	if sequence.param1 == "?" then
		cmd = "$calt?"
	else
		cmd =  cmd..",".."0"..","..math.floor(MTS+0.5)..",".."32468"..",".."33068"
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,"\r"," ")
		return response
	end
	return false
end




-- 月份名称到数字的映射表（支持完整名称和缩写）
local month_map = {
    January = 1, Jan = 1, Jany = 1,
    February = 2, Feb = 2, Feby = 2,
    March = 3, Mar = 3, Mch = 3,
    April = 4, Apr = 4, Apl = 4,
    May = 5,
    June = 6, Jun = 6,
    July = 7, Jul = 7, Jy = 7,
    August = 8, Aug = 8, Ag = 8,
    September = 9, Sep = 9, Sept = 9, Spt = 9,
    October = 10, Oct = 10, Octr = 10,
    November = 11, Nov = 11, Nv = 11,
    December = 12, Dec = 12, Dc = 12
}

-- 将时间字符串转换为时间表（用于 os.time）
local function parse_time(time_str)
    -- 尝试匹配格式: "July 18 2025 12:05:46"
    local month_str, day, year, hour, min, sec = 
        time_str:match("(%a+)%s+(%d+)%s+(%d+)%s+(%d+):(%d+):(%d+)")
    
    if not month_str then
        return nil, "无法解析时间格式"
    end
    
    -- 查找月份数字（不区分大小写）
    local month = nil
    for k, v in pairs(month_map) do
        if k:lower() == month_str:sub(1, #k):lower() then
            month = v
            break
        end
    end
    
    if not month then
        return nil, "无法识别的月份: " .. month_str
    end
    
    -- 转换为数字
    year, day = tonumber(year), tonumber(day)
    hour, min, sec = tonumber(hour), tonumber(min), tonumber(sec)
    
    if not (year and day and hour and min and sec) then
        return nil, "无效的数字格式"
    end
    
    -- 返回时间表（os.time 格式）
    return {
        year = year,
        month = month,
        day = day,
        hour = hour,
        min = min,
        sec = sec
    }
end


local function extractAndValidateLog(logText)
    local result = {}
    local lines = {}
    
    -- 分割文本为行
    for line in logText:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end
    
    -- 提取产品SN（第一行）
    if #lines >= 1 then
        result.sn = lines[1]
    end
    
    -- 提取版本信息（第二行）
    if #lines >= 2 then
        result.softwareVersion = lines[2]
    end
    
    -- 提取系统时间（第三行）
    if #lines >= 3 then
        result.dutSystemTime = lines[3]
    end
    
    -- 提取血糖校准信息（查找以三位数字开头的行）
    for _, line in ipairs(lines) do
        -- 匹配格式：三位数字 + 空格 + 日期时间
        local calibValue, calibTime = line:match("^(%d%d%d)%s+([A-Za-z]+%s+%d+%s+%d%d%d%d%s+%d%d:%d%d)")
        if calibValue and calibTime then
            result.calibration = {
                value = calibValue,
                time = calibTime..":00"
            }
            break
        end
    end
    
    return result
end



local memLog = ""

function FNC.logVerify(sequence)
    -- 调用函数并打印结果
    local logData = extractAndValidateLog(memLog)

    -- 输出提取的信息
    print("=== log message ===")
    print("SN:", logData.sn)
    print("softwareVersion:", logData.softwareVersion)
    print("dut systime:", logData.dutSystemTime)
    print("functgluc:", logData.calibration.value)
    print("functgluc cal time:", logData.calibration.time)
    -- local systime =  time_utils.get_format_time_string_ms("yyyy-MM-dd HH:mm")
    local systime =  math.floor(time_utils.get_unix_time_ms()/1000+0.5)
    local dutsystime = parse_time(logData.dutSystemTime)
    print(systime)
    local functglucCalTime = parse_time(logData.calibration.time)
    functglucCalTime = os.time(functglucCalTime)
    print(functglucCalTime)
    -- print(os.date("%Y-%m-%d %H:%M:%S", systime))
    local timestamp = os.time(dutsystime)
    print(timestamp)
    print("dut systime"..os.date("%Y-%m-%d %H:%M:%S", timestamp))
    print("test systime"..os.date("%Y-%m-%d %H:%M:%S", systime))
    print("functglucCal time"..os.date("%Y-%m-%d %H:%M:%S", functglucCalTime))
    if sequence.param1 == "SN" then
    	if logData.sn == SN then
         	return logData.sn
        else
        	print("Unexpected serialNumber")
        	return false
        end
    elseif sequence.param1 == "SWVer" then
        return logData.softwareVersion
    elseif sequence.param1 == "RTC_deviation" then
        -- 输出时间验证结果
        print("\n=== time verify ===")
        local timeDifference = math.abs(tonumber(systime) - tonumber(timestamp) - extraSec)
        print(timeDifference)
        return timeDifference
    elseif sequence.param1 == "recent_glucose_diff" then
        local recent_glucose_diff = math.abs((tonumber(systime) - tonumber(functglucCalTime)))
        print(recent_glucose_diff)
        return recent_glucose_diff
    else
    	print("Not vaild key")
        return false
    end
end



local functgluc = ""
function FNC.log(sequence)
	local cmd = "$log,1"
	local response = fncObj:sendReceive(cmd, 1000)
	
	for i = 1,10 do
		if response == "" then
			print("got nil from FNC")
			return false
		elseif string.find(response,"Fail") then
			print("Error CMD "..cmd)
			return false
		elseif string.find(response,"Log Not Found") then
			response = fncObj:sendReceive(cmd, 1000)
			time_utils.delay(1000)
		else
			print("Got message form FNC"..response)
			local functgluc = tonumber(response:match("\n(%d%d%d)%s")) 
			return functgluc
		end
	end
	return false
end


function FNC.mem(sequence)
	local cmd = "mem"
	fncObj:clearBuffer()
	fncObj:writeString(cmd)
	time_utils.delay(300)
	local response = fncObj:readString()
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		memLog = response 
		return true
	end
	return false
end


function FNC.temp(sequence)
	local cmd = "$temp"
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"Fail") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
		response = string.gsub(response,"\n","")
		response = string.gsub(response,","," ")
		local temp = string.match(response,"Temperature =  (.-) %*C ") 
		if temp and sequence.param1 then
			return math.abs(tonumber(temp) - tonumber(sequence.param1))
		else
			return false
		end
	end
	return false
end



function FNC.hwda(sequence)
	local Ihwda = nil
	local smu = require("instrument.SMU2901APy")
	local startcmd = "$hwda,0"
	fncObj:writeString(startcmd)
	time_utils.delay(220)
	local dataTable = {}
	for i = 1,50 do
		Ihwda = smu.measureCurrent() * 1e6
		if Ihwda > 1400 then
			break
		end
		table.insert(dataTable,Ihwda)
		print("BBBBBTTTTTTTT"..Ihwda)
	end
	-- time_utils.delay(500)
	-- arm.SetIO({param1="MEAS_CURR_1",param2="CONNECT"})
	-- time_utils.delay(1000)
	-- arm.SetIO({param1="MEAS_CURR_2",param2="CONNECT"})
	-- Ihwda = dmm:measureValue("C3A","uA","DC")
	-- print("BBBBBMMMMMMMM"..Ihwda)
	for i = 1,10 do
		local data = fncObj:readString()
		time_utils.delay(200)
		if #data > 0 then
			-- Ihwda = smu.measureCurrent() * 1e6
			-- print("TTTTTTTT"..Ihwda)
			-- Ihwda = dmm:measureValue("C3A","uA","DC")
			-- print("MMMMMMMM"..Ihwda)
			break
		end
	end
	-- arm.SetIO({param1="MEAS_CURR_1",param2="DISCONNECT"})
	-- time_utils.delay(1000)
	-- arm.SetIO({param1="MEAS_CURR_2",param2="DISCONNECT"})
	time_utils.delay(500)
	arm.SetIO({param1="SW2_TO_GND",param2="CONNECT"})
	time_utils.delay(500)
	arm.SetIO({param1="SW2_TO_GND",param2="DISCONNECT"})
	fncObj:clearBuffer()
	return MATH.Max(dataTable)
end


function FNC.glucoseVal(sequence)
	local cmd = "$log,1"
	local response = fncObj:sendReceive(cmd, 1000)
	local result = string.match(text, "\n%s*(%d+)")
	print(result)
	return result
end



print("< FNC > Load instrument.FNC.lua Success")
return FNC