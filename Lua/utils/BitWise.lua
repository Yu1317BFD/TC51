local BitWise = {};
print("< BitWise > Load utils.BitWise.lua ...")
--[[---------------------------------
--Version : V1.0
--Author  : Yuekie
--Date    : 20230114
--Comment : First Relese
--]] ---------------------------------

local MATRIX_AND = {{0, 0}, {0, 1}}
local MATRIX_OR = {{0, 1}, {1, 1}}
local MATRIX_XOR = {{0, 1}, {1, 0}}
local MATRIX_XNOR = {{1, 0}, {0, 1}}

local function operateBits(x, y, matrix)
    local z = 0
    local pow = 1
    while x > 0 or y > 0 do
        z = z + (matrix[x % 2 + 1][y % 2 + 1] * pow)
        pow = pow * 2
        x = math.floor(x / 2)
        y = math.floor(y / 2)
    end
    return z
end

function BitWise.AND(data1, data2)
    return operateBits(data1, data2, MATRIX_AND)
end

function BitWise.OR(data1, data2)
    return operateBits(data1, data2, MATRIX_OR)
end

function BitWise.NOT(data, bitSize)
    return 2 ^ bitSize - 1 - data;
end

function BitWise.NAND(data1, data2)
    return BitWise.NOT(operateBits(data1, data2, MATRIX_AND))
end

function BitWise.XNOR(data1, data2)
    return operateBits(data1, data2, MATRIX_XNOR)
end

function BitWise.XOR(data1, data2)
    return operateBits(data1, data2, MATRIX_XOR)
end

function BitWise.NOR(data1, data2)
    return BitWise.NOT(operateBits(data1, data2, MATRIX_XOR))
end

function BitWise.lShift(data, sBits)
    return data * (2 ^ sBits);
end

function BitWise.rShift(data, sBits)
    return math.floor(data / (2 ^ sBits));
end

function BitWise.bit(data, index)
    return BitWise.rShift(data, index) % 2
end

function BitWise.bitSize(data)
    local sizeArr = {8, 16, 24, 32, 40, 48, 56, 64}
    for _, v in ipairs(sizeArr) do
        if data <= (2 ^ v - 1) then
            return v;
        end
    end
end

function BitWise.reverse(data, bitSize)
    local revData = 0
    for i = 1, bitSize do
        revData = revData * 2 + (data % 2)
        data = math.floor(data / 2)
    end
    return revData
end

------------------ test code ------------------
-- local d1 = 0x1
-- local d2 = 0x5
-- print(BitWise.AND(d1,d2))
-- print("d1,d2",d1,d2)
-- print(BitWise.reverse(0x1021,16))
------------------ test code ------------------

print("< BitWise > Load utils.BitWise.lua Success")
return BitWise;
