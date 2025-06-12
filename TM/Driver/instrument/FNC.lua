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
    fncObj:setTerminalString("\r\n")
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
	local cmd = "$form?"
	local response = fncObj:sendReceive(cmd, 1000)
	if response == "" then
		print("got nil from FNC")
		return false
	end
	return string.gsub(response,"\n",";")
end



print("< FNC > Load instrument.FNC.lua Success")
return FNC