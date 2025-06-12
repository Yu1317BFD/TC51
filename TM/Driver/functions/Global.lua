print("< global > Load functions.Global.lua ...")

local Global = {}
local json = require "dkjson"
local time_utils = require "utils.time_utils"
local UnitUtil = require("utils.UnitUtil")
local common = require("utils.common")
local log = require("utils.LogFile")
local Version = require("functions.Version")
local tc   = require("TestContext.TestContext")
local BitWise = require("utils.BitWise")
local GlobalUtil = require("utils.GlobalUtil")

Global.ContextData = {};
Global.PrevItemPassFlag = {};
function Global.ClearContext()
	Global.ContextData = nil;
	Global.ContextData = {};

	Global.PrevItemPassFlag = nil;
	Global.PrevItemPassFlag = {};
	return true;
end

function Global.GetContext(sequence)
	return Global.ContextData[tostring(sequence and sequence.param1)] or "";
end

function Global.SetContext(sequence)
	-- body
	if sequence.param2 ~= nil then
		local key = tostring(sequence.param2);
		local value = tonumber(sequence.param1) or tostring(sequence.param1);
		Global.ContextData[tostring(key)] = value;
		return Global.GetContext(key);
	end
	return "--FAIL--no key in param2";
end

-- function Global.getShareFolderPath(path)
-- 	local newPath = "\\\\"..info.ipcname;
-- 	local pathContent = common.split(path,"\\");
-- 	newPath = newPath.."\\"..pathContent[#pathContent-2].."\\"..pathContent[#pathContent-1]..".DONE";
-- 	return newPath;
-- end

function Global.GetContextValue(sequence)
	local key = tostring(sequence and sequence.param1);	
	return tc:GetValue(key);
end

function Global.GetSocketValue(sequence)
	return tc:GetSocketValue();
end

function Global.GetUUTInfo(sequence)
	local uutInfo = tc:GetUUTInfo() or {};
	local key = tostring(sequence and sequence.param1);	
	return uutInfo[key] or 0;
end

function Global.GetVersionInfo(sequence)
	local key = tostring(sequence and sequence.param1);	
	local version = Version.GetVersionInfo(key);
	if version == nil then
		return "--FAIL--invalid key"
	else
		return version;
	end
end

function Global.Skip(sequence)
	return "--SKIP--";
end

function Global.GetDCR(sequence)
	if sequence.unit and sequence.unit ~= "" then
		return UnitUtil.convert_units(CONFIG.DCR, "OHM", sequence.unit)--CONFIG.DCR
	else
		return CONFIG.DCR
	end
end

function Global.GetIntegrateFactor(sequence)
	return CONFIG.INTEGRATE_FACTOR;
end

function Global.GetConfigInfo(sequence)
	if sequence and CONFIG[tostring(sequence.param1)] ~=  nil then
		-- if tostring(sequence.param1) == "DCR_AUDIT_TIME" or tostring(sequence.param1) == "CONO_AUDIT_TIME" then
		-- 	local timeStamp = time_utils.get_time_from_2017_s();
		--     print("Global->>GetConfigInfo : time elapse from 2017/1/1 0:0:0(s)",timeStamp);
		--     timeStamp = timeStamp/3600 + 0.5;
		--     timeStamp = math.ceil(timeStamp);
		--     print("Global->>GetConfigInfo : time elapse from 2017/1/1 0:0:0(h)",timeStamp);
		--     return timeStamp - 5;
		-- end
		return CONFIG[tostring(sequence.param1)];
	end
	return "--FAIL--invalid key";
end

function Global.SimulateRun(sequence)
	-- body
	local baseTime  = tonumber(sequence.param1);
	local limitTime = tonumber(sequence.param2); 
	local delayTime = baseTime + time_utils.get_random_number(limitTime, false)
	print("SimulateRun random time : ",delayTime);
	time_utils.delay(delayTime * 1000 - 400);
	return true;
end

function Global.Delay(sequence)
	local time_ms = sequence and sequence.param1 and tonumber(sequence.param1);
	if time_ms == nil or time_ms <= 0 then
		return "--FAIL--invalid delay time param"
	end
	return time_utils.delay(time_ms);
end

function Global.RandomNumber(sequence)
	-- body
	local base = sequence and sequence.param1 and tonumber(sequence.param1)
	return time_utils.get_random_number(base)
end

function Global.ReadIPCRAMUsageInfo(sequence)
	-- body
	if GlobalUtil.getMemStatus() ~= nil then
		return true;
	else
		return "--FAIL--get RAM usage info fail";
	end
end

function Global.GetIPCRAMUsageInfo(sequence)
	-- body
	if sequence == nil then
		return "--FAIL--invalid sequence"
	end

	if GlobalUtil.RAMUsageInfo[tostring(sequence.param1)] then
		if sequence.unit then
			return UnitUtil.convert_units(GlobalUtil.RAMUsageInfo[tostring(sequence.param1)],"KB",sequence.unit,1024);
		end
		return GlobalUtil.RAMUsageInfo[tostring(sequence.param1)]
	end

	return "--FAIL--0";
end

function Global.ReadIPCDiskSpaceInfo(sequence)
	-- body
	if sequence == nil then
		return "--FAIL--invalid sequence"
	end

	local diskName = string.match(tostring(sequence.param1),"%a");
	if GlobalUtil.getDiskStatus(diskName..":") ~= nil then
		return true;
	else
		return "--FAIL--get disk usage info fail";
	end
end

function Global.GetIPCDiskSpaceInfo(sequence)
	-- body
	if sequence == nil then
		return "--FAIL--invalid sequence"
	end

	if GlobalUtil.DiskUsageInfo[tostring(sequence.param1)] then
		if sequence.unit then
			return UnitUtil.convert_units(GlobalUtil.DiskUsageInfo[tostring(sequence.param1)],"B",sequence.unit,1024);
		end
		return GlobalUtil.DiskUsageInfo[tostring(sequence.param1)]
	end

	return "--FAIL--0";
end
	
function Global.SetPrevItemPassFlag(sequence)
  -- body
  local key = sequence and tostring(sequence.param1);
  if sequence.prev_item_result == false then
	Global.PrevItemPassFlag[key] = false;
  else
    Global.PrevItemPassFlag[key] = true;
  end
  return true;
end

-- local function readVisionVerion()
-- 	-- body
-- 	local fp = io.open("D:\\Vision_Version.txt","r");
-- 	if fp then
-- 		local Ver = fp:read("*all");
-- 		Ver = tostring(Ver);
-- 		Ver = string.match(Ver,".*Version:([%.%w]+)");
-- 		if Ver and (not string.find(Ver," ")) then
-- 			return Ver;
-- 		end
-- 		fp:close();
-- 	end

-- 	return nil;
-- end
-- Global.visVer = readVisionVerion();
-- if Global.visVer == info.visionversion then
-- 	Global.visVer = nil;
-- end

print("< global > Load functions.global.lua Success")

return Global