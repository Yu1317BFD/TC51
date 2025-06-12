local bit32 = require "bit"

local bit = bit32:new()
T = { 0x37, 0x38, 0x00, 0x36 }
local ret = 0x00
for i=1, #T do
    ret = bit:_xor(ret, T[i]) 
end
print(string.format("%02X", ret))