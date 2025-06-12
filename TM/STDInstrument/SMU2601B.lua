local FileUtil = require("utils.FileUtil")
local UnitUtil = require("utils.UnitUtil")
local TcpClient = require("console.TcpClient")
local SMU2601B = TcpClient:inherit()

-- SMU Ethernet DST port: 5030
-- SMU Ethernet RAW-SOCKET port: 5025
-- Connect SMU should open as below sequence:
-- Connect DST port, then disconnect the DST port, this step will delete all the existed socket connection;
-- Connect RAW-SOCKET port;
local SMU_DST_PORT = 5030;
local SMU_RAW_SOCKET_PORT = 5025;
local SMU_VOLT_MAX = 20
local SMU_CURR_MAX = 5
local frame_end_flag = "FrameEnd\r\n";

SMU2601B.senseMode = 2;
SMU2601B.enableHighCapMode = 0;

local function GetTSPFile()
    local filepath = CurrentDir() .. "\\STDinstrument\\pulseinterface.tsp";
    local tempString = FileUtil.ReadFile(filepath);
    return tempString
end

local function AverageOfDataString(dataString)
    local value = -999;
    local sum = 0;
    local index = 0;
    for v in tostring(dataString):gmatch("([^,]+)") do
        v = tonumber(v);
        if (v) then
            index = index + 1;
            sum = sum + v;
        end
    end
    if index > 0 then
        value = sum / index;
        print("AverageOfDataString :", value);
    else
        print("AverageOfDataString is -999 because of data length is 0");
    end
    return value;
end

function SMU2601B:getHighCapMode()
    -- body
    local isCapMode = 0;
    if self.enableHighCapMode == 1 then
        isCapMode = 1;
    end
    self.enableHighCapMode = 0;
    return isCapMode;
end

function SMU2601B:openEx(ip, port)
    local original_tsp_string = GetTSPFile()
    if self:open(tostring(ip) .. ":" .. tostring(port)) == false then
        assert(false, "Open 2601b Port fail");
    end

    self:setDetectString(frame_end_flag);
    self:writeString(original_tsp_string);
end

function SMU2601B:closeEx(ip, port)
    local original_tsp_string = GetTSPFile()
    if self:close(tostring(ip) .. ":" .. tostring(port)) == false then
        assert(false, "Close 2601b Port fail");
        return false
    else
        print("Close 2601b Port ok")
        return true
    end
    self:setDetectString(frame_end_flag);
    self:writeString(original_tsp_string);
end

function SMU2601B:measureCurrent(rangei, NPLC)
    local current = 0;
    local range_i = 0
    if rangei ~= nil and tonumber(rangei) then
        range_i = tonumber(rangei)
    end

    local _NPLC = 0.1;
    if NPLC ~= nil and tonumber(NPLC) then
        _NPLC = tonumber(NPLC)
    end

    local cmd = "measure_current(rangei,NPLC)\r\n";
    cmd = cmd:gsub("rangei", range_i);
    cmd = cmd:gsub("NPLC", _NPLC);
    local data = self:sendReceive(cmd, 2000);
    local curr_str = tostring(data):match("CurrentStart:(.-)CurrentEnd");
    current = AverageOfDataString(curr_str);
    return current;
end

function SMU2601B:measureVoltage(rangev, NPLC)
    local voltage = 0;
    -- local cmd = [[
    --  smua.measure.nplc = 0.001
    --  format.data = format.ASCII
    --  print("VoltageStart:\r\n")
    --  print(smua.measure.v())
    --  print("VoltageEnd\r\n")
    -- ]]
    local range_v = 0;
    if rangev ~= nil and tonumber(rangev) then
        range_v = tonumber(rangev)
    end

    local _NPLC = 0.1;
    if NPLC ~= nil and tonumber(NPLC) then
        _NPLC = tonumber(NPLC)
    end

    local cmd = "measure_voltage(rangev,NPLC)\r\n";
    cmd = cmd:gsub("rangev", range_v);
    cmd = cmd:gsub("NPLC", _NPLC);
    local data = self:sendReceive(cmd, 2000);
    local volt_str = tostring(data):match("VoltageStart:(.-)VoltageEnd");
    voltage = AverageOfDataString(volt_str);
    return voltage;
end

function SMU2601B:outputCurrent(current, limitv, senseMode, rangei)
    local curr = tonumber(current);
    local limit_v = SMU_VOLT_MAX;
    if limitv ~= nil and tonumber(limitv) then
        limit_v = tonumber(limitv);
    end

    local sense_Mode = 2;
    if senseMode and tonumber(senseMode) == 2 then
        sense_Mode = 2;
    end

    local range_i = 0;
    if rangei ~= nil and tonumber(rangei) then
        range_i = tonumber(rangei);
    end
    -- local cmd = "reset()\r\noutput_curr(leveli,limitv,senseMode,rangei,enable_highc)\r\n";
    local cmd = "output_curr(leveli,limitv,senseMode,rangei,enable_highc)\r\n";
    cmd = cmd:gsub("leveli", curr);
    cmd = cmd:gsub("limitv", limit_v);
    cmd = cmd:gsub("senseMode", sense_Mode);
    cmd = cmd:gsub("rangei", range_i);
    cmd = cmd:gsub("enable_highc", self:getHighCapMode());
    self:writeString(cmd);
    return true;
end

function SMU2601B:outputVoltage(voltage, limiti, senseMode, rangev)

    local vol = tonumber(voltage);
    local limit_i = SMU_CURR_MAX;
    if limiti ~= nil and tonumber(limiti) then
        limit_i = tonumber(limiti)
    end

    local sense_Mode = 2;
    if senseMode and tonumber(senseMode) == 2 then
        sense_Mode = 2;
    end

    local range_v = 0;
    if rangev ~= nil and tonumber(rangev) then
        range_v = tonumber(rangev)
    end

    -- local cmd = "reset()\r\noutput_volt(levelv,limiti,senseMode,rangev,enable_highc)\r\n";
    local cmd = "output_volt(levelv,limiti,senseMode,rangev,enable_highc)\r\n";
    cmd = cmd:gsub("levelv", vol);
    cmd = cmd:gsub("limiti", limit_i);
    cmd = cmd:gsub("senseMode", sense_Mode);
    cmd = cmd:gsub("rangev", range_v);
    cmd = cmd:gsub("enable_highc", self:getHighCapMode());
    self:writeString(cmd);
    return true;
end

function SMU2601B:outputSource(value, limit, unit)
    local ret = nil
    if UnitUtil.isUnit(unit) then
        if string.find(string.upper(unit), "A") then
            local valueEx = UnitUtil.convert_units(value, unit, "A")
            local limitEx = UnitUtil.convert_units(limit, unit, "V")
            ret = self:outputCurrent(tonumber(valueEx), tonumber(limitEx))
        else
            local valueEx = UnitUtil.convert_units(value, unit, "V")
            local limitEx = UnitUtil.convert_units(limit, unit, "A")
            ret = self:outputVoltage(tonumber(valueEx), tonumber(limitEx))
        end
    else
        error("SMU2601B:outputSource->>ERR1001:Unknown SMU2601B Measure unit")
    end
    return ret;
end

function SMU2601B:measureValue(unit)
    local ret = nil
    if UnitUtil.isUnit(unit) then
        if string.find(string.upper(unit), "A") then
            local curr = self:measureCurrent()
            ret = UnitUtil.convert_units(curr, "A", unit)
        else
            local volt = self:measureVoltage()
            ret = UnitUtil.convert_units(volt, "V", unit)
        end
    else
        error("SMU2601B:measureValue->>ERR1001:Unknown SMU2601B Measure unit")
    end
    return ret
end

return SMU2601B
