print("<"..tostring(args.uut).." TMSync > : load from TestContext.TMSync.lua...")

local ZmqClient = require("console.ZmqClient");
local TMSync = ZmqClient:inherit()
local func_open = TMSync.open
local json = require "dkjson"
local uuid = require("utils.uuid");
local time_utils = require("utils.time_utils")
local JsonUtil = require("utils.JsonUtil")
local TMSyncPort = {}

local function loadTMSyncZmqports()
	local jsonFile = JoinPath(JoinPath(CurrentDir(),"TesterConfig"),"TMSyncZmqports.json")
	print("read zmq port from file:", portFile)
	TMSyncPort = assert(JsonUtil.readJsonTable(jsonFile), string.format("json decode error from file:%s!", jsonFile))
end
loadTMSyncZmqports()

function TMSync:getZmqPort(portName, module, slots, uut)
	return TMSyncPort[portName] + tonumber(module) * tonumber(slots) + tonumber(uut)
end

function TMSync:open(port)
    self:setDetectString("\r\n")
    self:setTerminalString("\r\n")
    local zmqAddress = string.format("tcp://127.0.0.1:%d;tcp://127.0.0.1:%d", 10000 + port , port)
    return func_open(self, zmqAddress)
end

local function payloadMsg(method, kwargs)
	-- body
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

function TMSync:sendReceiveMsg(method, kwargs, timeout)
	-- body
	local msg = payloadMsg(method, kwargs)
	return self:sendReceive(msg,timeout)
end

function TMSync:sendMsg(method, kwargs, timeout)
	-- body
	local msg = payloadMsg(method, kwargs)
	self:setReqTimeout(timeout or 1000)
	return self:writeString(msg)
end

function TMSync:triggerStartTest(sequence)
	local kwargs = {};
	return self:sendMsg("StartTest", kwargs, 500)
end

print("<"..tostring(args.uut).." TMSync > : load from TestContext.TMSync.lua success")

return TMSync;