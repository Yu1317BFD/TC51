print("< seq_skip > Load functions.seq_skip.lua ...")

local seq_skip = {}
local BitWise = require("utils.BitWise")

seq_skip.flagBits = 0
seq_skip.contextData = {}
function seq_skip.clearFlag()
	seq_skip.flagBits = 0
	print("seq_skip->>setFlag: Clear all flag")
	return true
end

function seq_skip.clearAll()
	seq_skip.clearFlag()
	seq_skip.contextData = nil
	seq_skip.contextData = {}
	return true
end

function seq_skip.isSkip()
	return 0 ~= seq_skip.flagBits
end

function seq_skip.getContext(sequence)
	return seq_skip.contextData[tostring(sequence and sequence.param1)] or "";
end

function seq_skip.setContext(sequence)
	-- body
	if sequence.param2 ~= nil then
		local key = tostring(sequence.param2)
		local value = tonumber(sequence.param1) or tostring(sequence.param1)
		seq_skip.contextData[key] = value
		return value
	end
	return "--FAIL--no key in param2";
end

function seq_skip.setFlag(sequence)
	-- body
	local param1 = (sequence and sequence.param1 and (tonumber(sequence.param1) or tostring(sequence.param1))) or "false";
	local parTab = sequence and sequence.param2 
	-- {"seqSkip":"set", "value":0, "source":"preResult", "level":1, "equalSkip":true}

	if parTab.seqSkip == "clear" then
		if parTab.level then
			seq_skip.flagBits = BitWise.AND(seq_skip.flagBits, BitWise.NOT(2^parTab.level, 8))
			print("seq_skip->>setFlag: Clear flag with level", parTab.level)
		else
			seq_skip.clearFlag()
		end
	elseif parTab.seqSkip == "set" then
		local flagValue = nil
		if parTab.source == "preResult" then
			flagValue = sequence.prev_item_result
		elseif type(parTab.source) == "string" and string.sub(parTab.source, 1, 1) == "@" then
			local key = string.sub(parTab.source, 2, #parTab.source)
			flagValue = seq_skip.getContext({param1 = key})
		else
			flagValue = parTab.source
		end

		print("seq_skip->>setFlag: flagValue", tostring(flagValue))
		if (parTab.equalSkip and flagValue == parTab.value) 
		or ((not parTab.equalSkip) and (flagValue ~= parTab.value)) then
			seq_skip.flagBits = BitWise.OR(seq_skip.flagBits, 2^parTab.level)
			print("seq_skip->>setFlag: Set flag with level", parTab.level)
		end
	end
	return true
end

function seq_skip.getFlag(sequence)
	local index   = (sequence and sequence.param1 and tonumber(sequence.param1)) or 0
	local bitFlag = BitWise.bit(seq_skip.flagBits,index)
	if bitFlag == nil then
		return "--FAIL--invalid index"
	end
	return bitFlag
end

function seq_skip.getCount(sequence)
	local skipFlag = seq_skip.flagBits
	local count = 0
	while skipFlag ~= 0 do
		if skipFlag%2 == 1 then
			count = count + 1
		end
		skipFlag = math.floor(skipFlag/2)
	end

	return count
end

function seq_skip.getCountByIndexs(sequence)
	--sequence.param1 [0,2,5]
	local indexs = sequence and sequence.param1
	local count = 0
	for i,v in ipairs(indexs) do
		if BitWise.bit(seq_skip.flagBits, tonumber(v)) == 1 then
			count = count + 1;
		end
	end

	return count
end

print("< seq_skip > Load functions.seq_skip.lua Success")
return seq_skip