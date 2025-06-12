-- bit operation
local M = {}

local data32 = {}
for i = 1, 32 do
    data32[i] = 2 ^ (32 - i)
end

function M:new()
    local obj = {}
    setmetatable(obj, self)
    self.__index = self

    return obj
end

local function _b2d(arg)
    local nr = 0
    for i = 1, 32 do
        if arg[i] == 1 then
            nr = nr + data32[i]
        end
    end
    return nr
end

local function _d2b(arg)
    arg = arg >= 0 and arg or (0xFFFFFFFF + arg + 1)
    local tr = {}
    for i = 1, 32 do
        if arg >= data32[i] then
            tr[i] = 1
            arg = arg - data32[i]
        else
            tr[i] = 0
        end
    end
    return tr
end

function M:_and(a, b)
    local op1 = _d2b(a)
    local op2 = _d2b(b)
    local r = {}

    for i = 1, 32 do
        if op1[i] == 1 and op2[i] == 1 then
            r[i] = 1
        else
            r[i] = 0
        end
    end
    return _b2d(r)
end

function M:_xor(a, b)
    local op1 = _d2b(a)
    local op2 = _d2b(b)
    local r = {}
    for i = 1, 32 do
        if op1[i] == 0 then
            r[i] = op2[i]
        else
            if op2[i] == 0 then
                r[i] = 1
            else
                r[i] = 0
            end
        end
    end
    return _b2d(r)
end

function M:_rshift(a, n)
    local op1 = _d2b(a)
    n = n <= 32 and n or 32
    n = n >= 0 and n or 0

    for i = 32, n + 1, -1 do
        op1[i] = op1[i - n]
    end
    for i = 1, n do
        op1[i] = 0
    end

    return _b2d(op1)
end

function M:_lshift(a, n)
    local op1 = _d2b(a)
    n = n <= 32 and n or 32
    n = n >= 0 and n or 0
    for i = 1, 32 - n do
        op1[i] = op1[i + n]
    end
    for i = 32 - n + 1, 32 do
        op1[i] = 0
    end
    return bit_b2d(op1)
end

function M:_not(a)
    local op1 = _d2b(a)
    local r = {}

    for i = 1, 32 do
        if op1[i] == 1 then
            r[i] = 0
        else
            r[i] = 1
        end
    end
    return _b2d(r)
end

function M:_or(a, b)
    local op1 = _d2b(a)
    local op2 = _d2b(b)
    local r = {}

    for i = 1, 32 do
        if op1[i] == 1 or op2[i] == 1 then
            r[i] = 1
        else
            r[i] = 0
        end
    end
    return _b2d(r)
end

return M
