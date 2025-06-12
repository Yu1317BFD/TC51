local UnitUtil = require("utils.UnitUtil")
local TcpClient = require("console.TcpClient")
local UFC53230A = TcpClient:inherit()

function UFC53230A:reset()
    self:writeString("*RST");
    self:writeString("*CLS");
end

function UFC53230A:readFreq(value, unit)
    -- backup cmd "COFigure:FREQuency?"
    -- MEASure:FREQuency?[{HZ},{resolution},{channel}]
    value = UnitUtil.convert_units(value, unit, "HZ")

    local cmd = "MEAS:FREQ?" .. value .. ",0.1,(@1)"
    local ret = self:sendReceive(cmd, 2000);
    local par = nil;
    ret, par = string.match(tostring(ret), "([+-]?%d.-)E([+-]?%d*)[\r\n]");
    assert(ret ~= nil, "Read 53230a Error (Current Data Format Error):\r\n" .. tostring(ret));
    ret = ret * 10 ^ par;
    ret = string.format("%.6f", ret);
    return tonumber(ret);
end

return UFC53230A
