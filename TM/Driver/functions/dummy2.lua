
local ztimer  = require "lzmq.timer"
local time_utils = require("utils.time_utils")

local dummy2 = {}
dummy2.deviceName = ""
dummy2.selfDefineVar = ""
dummy2.deviceList = {}
dummy2.nameList = {
    dummy2 = "dummy2_name", -- Object name  = Device name
    dummy3 = "dummy3_name" -- Object name  = Device name
};

function dummy2:inherit()
    local clone = {};
    for k, v in pairs(self) do
        clone[k] = v;
    end
    return clone;
end

function dummy2:new(deviceName)
    if dummy2.deviceList[deviceName] then
        return dummy2.deviceList[deviceName];
    end
    
    local clone = self:inherit()
    clone.deviceName = deviceName;
    dummy2.deviceList[deviceName] = clone;
    return clone;
end

function dummy2:delete()
    if dummy2.deviceList[self.deviceName] then
        dummy2.deviceList[self.deviceName] = nil
    end
end

function dummy2:add(sequence)
	-- return sequence.param1
	-- ztimer.sleep(3)
	print("self.selfDefineVar",self.selfDefineVar)
	print("self:skip",self:skip())
	return (sequence.param1 + sequence.param2)
end

function dummy2:skip( sequence)
	-- ztimer.sleep(3)
	return sequence.param1
end

function dummy2:delay( sequence)
	time_utils.delay(tonumber(sequence.param1));
	return true;
end

function dummy2:Sub( sequence)
	-- ztimer.sleep(3)
	return (sequence.param1 - sequence.param2)
end

function dummy2:mul( sequence)
	-- return "--FAIL--"
	-- return "--PASS--"
	-- ztimer.sleep(3)
	return (sequence.param1 * sequence.param2)
end

function dummy2:div( sequence)
	-- ztimer.sleep(3)
	return (sequence.param1 / sequence.param2)
end


function dummy2:init()
	print(self.deviceName.." init")
	return true
end

function dummy2:self_test()
	print(self.deviceName.." self_test")
	return true
end

function dummy2:clear_buffer()
	print(self.deviceName.." clear_buffer")
end


return dummy2
