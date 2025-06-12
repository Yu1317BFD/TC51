
local ztimer  = require "lzmq.timer"
local time_utils = require("utils.time_utils")
local dummy = {}

function dummy.jsonTest(sequence)
	-- body
	for i,v in ipairs(sequence.param1) do
		print("dummy.jsonTest param1",i,v)
	end

	for k,v in pairs(sequence.param2) do
		print("dummy.jsonTest param2",k,v)
	end

	return true
end

function dummy.add(sequence)
	-- return sequence.param1
	-- ztimer.sleep(3)
	return (sequence.param1 + sequence.param2)
end

function dummy.skip( sequence)
	-- ztimer.sleep(3)
	return sequence.param1
end

function dummy.testResult(sequence)
	-- body
	for k,v in pairs(sequence) do
		print("dummy.testResult",k,v)
	end
	return true
end

function dummy.delay( sequence)
	time_utils.delay(tonumber(sequence.param1));
	return true;
end

function dummy.Sub( sequence)
	-- ztimer.sleep(3)
	return (sequence.param1 - sequence.param2)
end

function dummy.mul( sequence)
	-- return "--FAIL--"
	-- return "--PASS--"
	-- ztimer.sleep(3)
	return (sequence.param1 * sequence.param2)
end

function dummy.div( sequence)
	-- ztimer.sleep(3)
	return (sequence.param1 / sequence.param2)
end


function dummy.init()
	print("dummy  init")
	return true
end

function dummy.self_test()
	print("dummy self_test")
	return true
end

function dummy.clear_buffer()
	print("dummy  clear_buffer")
end


return dummy
