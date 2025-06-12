--- Time utils
-- @module utils.time_utils
-- @alias time_utils_module
local zpoller = require "lzmq.poller"
local ztimer = require "lzmq.timer"
require("libGlobal");
local time_utils_module = {}
local unixTimeStamp_2017 = os.time{year=2017,month=1,day=1,hour=0,min=0,sec=0};
-- function time_utils.delay(sequence)
-- function time_utils.get_unix_time_ms()
-- function time_utils.get_time_delta_ms(start_time)
-- function time_utils.get_time_string_ms()

local poller = zpoller.new(1)

--- Delay (not a busywait)
-- @param ms
-- @return status (false if there was an error)
function time_utils_module.sleep(ms)
	local result, err = poller:poll(ms)
	return err == nil
end

function time_utils_module.delay(ms)
	return ztimer.sleep(ms);
end

--- Get unix time in MS
-- @return time in ms
function time_utils_module.get_unix_time_ms()
	return ztimer.absolute_time()
end

function time_utils_module.get_time_from_2017_s()
	return os.time() - unixTimeStamp_2017;
end

--- Get difference between a unix timestamp and the current time
-- @param start_time unix timestamp(in ms)
-- @return time difference in ms
function time_utils_module.get_time_delta_ms(start_time)
	return ztimer.absolute_elapsed(start_time)
end

--- Get a formatted time string for the current time.
-- Format will be used across all log files and print outputs. It is currently YEAR-MONTH-DAY 24HOUR:MIN:SEC.MS
-- @return formatted time string
-- @return unix time in ms
function time_utils_module.get_time_string_ms()
	-- local t = time_utils_module.get_unix_time_ms()
	-- local s = (math.floor(t/1000)+10) % 60
	-- local t_ms = t - 1000 * math.floor(t/1000)
	-- return os.date("%Y-%m-%d_%H-%M-", os.time())..tostring(s).."-"..string.format("%03d",t_ms)
	return GetTimeStampString();
end

function time_utils_module.get_format_time_string_ms(format)
	-- local t = time_utils_module.get_unix_time_ms()
	-- local s = (math.floor(t/1000)+10) % 60
	-- local t_ms = t - 1000 * math.floor(t/1000)
	-- return os.date("%Y-%m-%d_%H-%M-", os.time())..tostring(s).."-"..string.format("%03d",t_ms)
	local Format = format or "yyyy-MM-dd_HH:mm:ss.SSS"
	return GetFormatTimeStampString(Format);
end


time_utils_module.StartTime = 0;
time_utils_module.EndTime = 0;
function time_utils_module.getStartTestTime()
	local t = time_utils_module.get_unix_time_ms()
	time_utils_module.StartTime = t;
	local t_ms = t - 1000 * math.floor(t/1000)
	return os.date("%Y-%m-%d_%H-%M-%S-", os.time())..string.format("%03d",t_ms)
end

function time_utils_module.getEndTestTime()
	local t = time_utils_module.get_unix_time_ms()
	time_utils_module.EndTime = t;
	local t_ms = t - 1000 * math.floor(t/1000)
	return os.date("%Y-%m-%d_%H-%M-%S-", os.time())..string.format("%03d",t_ms)
end

function time_utils_module.getIntervalTime()
	local intervalTime = time_utils_module.EndTime - time_utils_module.StartTime;
	if intervalTime > 0 then
		return intervalTime;
	end
	return 0;
end

function time_utils_module.RandomFlag()
	local t = time_utils_module.get_unix_time_ms()
	local t_ms = t - 1000 * math.floor(t/1000)
	if tonumber(string.format("%03d",t_ms))%10 > 5 then
		return true;
	else
		return false;
	end
end

function time_utils_module.RandomNumber(base)
	local base_data = 1;
	local t = time_utils_module.get_unix_time_ms()
	local t_ms = t - 1000 * math.floor(t/1000)
	if base and tonumber(base) then
		base_data = tonumber(base);
	end
	local randTime = tonumber(string.format("%03d",t_ms))/1000 * base_data;
	print("create random number : ",randTime);
	return randTime;
end


function time_utils_module.RandomNumber_Ex(base)
	local base_data = 1;
	local t = time_utils_module.get_unix_time_ms()
	local t_ms = t - 1000 * math.floor(t/1000)
	if base and tonumber(base) then
		base_data = tonumber(base);
	end
	local randTime = tonumber(string.format("%03d",t_ms))
	if randTime%10 > 5 then
		randTime = -1 * randTime;
	end
	randTime = randTime/1000 * base_data;
	print("create random number : ",randTime);
	return randTime;
end

return time_utils_module