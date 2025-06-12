print("<"..tostring(args.uut).." TMPlugin > : load from TestContext.TMPlugin.lua...")

local TMPlugin = {}
local ZmqClient = require ("console.ZmqClient");
local json = require "dkjson"
local uuid = require("utils.uuid");
local time_utils = require("utils.time_utils")
TMPlugin.slot = 0;
TMPlugin.msgLevel = 
{
	None = 0,
	Information = 1,
	Question = 2,
	Error = 3,
}
local TMPluginName = "TMPlugin_REQ"
local _zmq = ZmqClient:new(TMPluginName);
_zmq:setDetectString("\r\n");

local function Connect(sequence)
	local ret = _zmq:open(zmqConf.get_addr("DEFAULT_REP_ADDR","UI_REP", args.module, args.slots, 0) .. ";" .. zmqConf.get_addr("DEFAULT_REP_ADDR","UI_PUB", args.module, args.slots, 0));
	if not ret then
		return "--FAIL--Connect TMSync fail"
	end
	return true;
end

local function Disconnect()
	_zmq:close()
end

local function payloadMsg(method, kwargs)
	local x = {};
	x["jsonrpc"] = "2.0"
	x["id"] = string.sub(uuid(),25,36)
	x["method"] = tostring(method);

	kwargs["slot"] = args.uut;
	kwargs["module"] = args.module;
	x["kwargs"] = kwargs;

	local msg = json.encode(x);
	return msg;
end

function TMPlugin.ShowMsgBox(errCode,errMsg,errTitle,level)
	local params = {};
	params["code"] = errCode or 0;
	params["title"] = errTitle or "";
	params["msg"] = errMsg or "";
	params["level"] = level or TMPlugin.msgLevel.Information

	local msg = payloadMsg("report", params)
	-- print("< TMPlugin.MessageBox > Send: ",msg)
	_zmq:setReqTimeout(500)
	local ret = _zmq:writeString(msg);
	-- print("< TMPlugin.MessageBox > Recv:",ret, "error:", err);
	return ret and true or false
end

function TMPlugin.ShowDialog(errCode,errMsg,errTitle,level)
	local params = {};
	params["code"] = errCode or 0;
	params["title"] = errTitle or "";
	params["msg"] = errMsg or "";
	params["level"] = level or TMPlugin.msgLevel.Information

	local msg = payloadMsg("dialog", params)
	-- print("< TMPlugin.MessageBox > Send: ",msg)
	-- _zmq:setReqTimeout(500)
	local ret = _zmq:sendReceive(msg, 3000);
	print("< TMPlugin.MessageBox > Recv:",ret, "error:", err);
	return ret
end

function TMPlugin.ShowMsgDialog(errCode,errMsg,errTitle)
	local title = errTitle or "Error";
	local ret = TMPlugin.ShowDialog(errCode,errMsg,title,TMPlugin.msgLevel.Information);
	return ret  -- Yes or No
end

function TMPlugin.ShowMsgDialogEx(sequence)
	return TMPlugin.ShowMsgDialog(tonumber(sequence.param1) or 0,tostring(sequence.param2),"report from test item");
end

function TMPlugin.ShowErrorMsgBox(errCode,errMsg,errTitle)
	local title = errTitle or "Error";
	TMPlugin.ShowMsgBox(errCode,errMsg,title,TMPlugin.msgLevel.Error);
end

function TMPlugin.ShowMsgAssert(errCode,errMsg,errTitle)
	local title = errTitle or "TM Launcher fail";
	TMPlugin.ShowMsgBox(errCode,errMsg,title,TMPlugin.msgLevel.Error);
	assert(false,errMsg);
end

function TMPlugin.ShowMsgBoxEx(sequence)
	return TMPlugin.ShowMsgBox(tonumber(sequence.param1) or 0,tostring(sequence.param2),"Error report from test item");
end

Connect();

print("<"..tostring(args.uut).." TMPlugin > : load from TestContext.TMPlugin.lua success")

return TMPlugin;