print("< callback > Load functions.callback.lua ...")

local _callback_ = {}
local global = require "functions.Global"
-- local JsonUtil = require("utils.JsonUtil");
-- local time_utils = require("utils.time_utils")
local common = require("utils.common")
local deviceReset = require("instrument.reset");
local tc = require("TestContext.TestContext");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();
local BLEObj = require("instrument.RF52832"):new("RF52832_deviceName")
local ECBObj = require("instrument.ECB"):new("ECB_deviceName")

-- local convey = require("instrument.Convoy")
-- local mix = require("instrument.MIX")
function _callback_.start_test(par)    --Initial function for startup test,you can add test initial code in here
	global.ClearContext();
	tc:ReadValue();
	local uutInfo = tc:GetUUTInfo() or {};
	local process_folder = tostring(tc:GetStationName()).."_"..tostring(tc:GetMLBSN())..os.date("-%Y-%m-%d-%H%M%S");
	process_folder = common.ParseFileOrFolderName(process_folder);
	CONFIG.PROCESS_LOG_PATH = JoinPath(CONFIG.PROCESS_LOG_BASE, process_folder)
	local engine_log_name = tostring(tc:GetStationName()).."_"..tostring(tc:GetStationStage()).."_"..tostring(tc:GetMLBSN()).."_"..os.date("EngineLog_%Y-%m-%d_%H%M%S")
	engine_log_name = common.ParseFileOrFolderName(engine_log_name);
	_Global_OpenEngineLog(CONFIG.PROCESS_LOG_PATH,engine_log_name);
	tc:WriteProcessPath(CONFIG.PROCESS_LOG_PATH);
	deviceReset.Reset();
	ECBObj:ctrlBox("close");
	-- <<Add your own onTest code below
	-->>Add your own onTest code above
	return true
end

function _callback_.end_test(par)   --Clear function for normal test finish.you can add clear function code in there when test normally finish.
	--<<Add your own onDone code below
	-->>Add your own onDone code above
	global.ClearContext();
	deviceReset.Reset();
	BLEObj:disconnectDevice();
	CONFIG.PROCESS_LOG_PATH = CONFIG.PROCESS_DEBUG --clear log name to step-debug
	_Global_CloseEngineLog();
	ECBObj:ctrlBox("open");
	BLEObj:disconnectDevice();
	return true
end

function _callback_.OnCloseTM()
	-- body
end

print("< callback > Load functions.callback.lua Success")
return _callback_
