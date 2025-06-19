print("< FNC > Load instrument.FNC.lua....")
local FNC = {}
local DeviceName = "FNC_DEVICE" .. args.id
local ZmqDevice = require("console.ZmqDevice")
local fncObj = ZmqDevice:new("COM7", "serial")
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




function FNC.open(sequence)
	local port = "COM4"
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
    if fncObj:open(tostring(port)) then
        return true;
    else
        print("       Opening fnc Core Board fail           ");
        return false;
    end
end



function FNC.close()
    print("====================================================>>>")
    print("FNC Name is: ", DeviceName);
    fncObj:close();
    fncObj:delete();
    print("<<<====================================================")
    return true;
end


function FNC.sendCmd(sequence)
	local cmd = sequence.param1
	local timeout = sequence.param2 and tonumber(sequence.param2) or 5000
    local response = fncObj:sendReceive(cmd, timeout)
    return response
end


function FNC.form(sequence)
	local cmd = "$form"
	if sequence and sequence.param1 then
		local T,S,D = string.match(sequence.param1,"(%d);(%d);(%d);")
		cmd = cmd..","..T..","..S..","..D
	else
		cmd = cmd.."?"
	end
	local response = fncObj:sendReceive(cmd..param, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	end
	return true
end

function FNC.vbias(sequence)
	local cmd = "$vbias"
	if sequence and sequence.param1 then
		for v in string.gmatch(sequence.param1,"(%d-);") do
        	cmd = cmd..","..v
    	end
	end
	local response = fncObj:sendReceive(cmd..param, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"FAIL") then
		print("Error vbias CMD")
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end

function FNC.calw(sequence)
	local cmd = "$calw"
	if sequence and sequence.param1 then
		for v in string.gmatch(sequence.param1,"(%d-);") do
        	cmd = cmd..","..v
    	end
	end
	local response = fncObj:sendReceive(cmd..param, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"FAIL") then
		print("Error calw CMD")
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end

function FNC.cali(sequence)
	ocal cmd = "$cali"
	if sequence and sequence.param1 then
		for v in string.gmatch(sequence.param1,"(%d-);") do
        	cmd = cmd..","..v
    	end
	end
	local response = fncObj:sendReceive(cmd..param, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"FAIL") then
		print("Error cali CMD")
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end

function FNC.setting(sequence)
	local cmd = sequence.param1
	if sequence and sequence.param2 then
		for v in string.gmatch(sequence.param2,"(%d-);") do
        	cmd = cmd..","..v
    	end
	end
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	elseif string.find(response,"FAIL") then
		print("Error CMD "..cmd)
		return false
	else
		print("Got message form FNC"..response)
	end
	return true
end






function FNC.confirm(sequence)
	fncObj:setTerminalString("\r")
	fncObj:setDetectString("!");
	local cmd = "$"
	local response = fncObj:sendReceive(cmd, 1000)
	for i = 1,10 do 
		if response == "" then
			print("got nil from FNC, try again, times: "..i)
		else
			fncObj:setDetectString("CMD OK");
			return true
		end
	end
	return false
end


function FNC.measFreq(sequence)
	local cmd = "Scalk1"
end



print("< FNC > Load instrument.FNC.lua Success")
return FNC