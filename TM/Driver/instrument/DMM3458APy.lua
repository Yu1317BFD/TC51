local FNC = require("instrument.FNC")
local time_utils = require("utils.time_utils")
print("< instrument > Load instrument.SMU2901APy.lua....")
local visaSocket = FNC.visaSocket
local DMM3458A = {}

function DMM3458A.connect(tcp_address)
    -- 确保只初始化一次
    if not self.obj then
        self.obj = ZmqDevice:new("DMM3458A_deviceName", "libTcp")
        self.type = "libTcp"  -- 明确记录连接类型
    end
    
    -- 关闭旧连接（如果存在）
    if self.obj:isOpen() then
        self.obj:close()
    end
    
    -- 建立新连接
    if not self.obj:open(tcp_address) then
        error("TCP connection failed: " .. tcp_address)
    end
    self:reset()
end

function DMM3458A.open(sequence)
    local deviceName = sequence.param1
    local resource = sequence.param2
    visaSocket:connectVisaDevice(deviceName, resource)
-- visaSocket:sendRecvFromPython("smu","IDN？")
    return true
end

function DMM3458A.reset()
    self:writeString("*RST\n")
    self:writeString("*CLS\n")
    self:writeString("SYSTEM:REMOTE\n")
end


function DMM3458A.measureValue(cmdmode, unit, mode)
    local cmd, unitEx
    local cmdUpper = string.upper(tostring(cmdmode))
    -- 3458A 指令
    if cmdUpper == "CAUTO" then
        cmd, unitEx = "MEAS:CURR?", "A"
    elseif cmdUpper == "C10A" then
        cmd, unitEx = "CURR:RANGE 10;MEAS:CURR?", "A"
    elseif cmdUpper == "VAUTO" then
        cmd, unitEx = "MEAS:VOLT?", "V"
    elseif cmdUpper == "V10V" then
        cmd, unitEx = "VOLT:RANGE 10;MEAS:VOLT?", "V"
    else
        error("Unsupported command mode")
    end

    -- 单位转换
    local scale = UnitUtil.isUnit(tostring(unit)) and UnitUtil.convert_units(1, unitEx, unit) or 1
    -- AC/DC 模式
    if mode and string.find(string.upper(unit), "V") then
        cmd = cmd:gsub("VOLT", "VOLT:AC")
    end

    local ret = self:sendReceive(cmd, 3000)
    if not ret then return nil, "Measurement failed" end
    -- 解析返回值（兼容科学计数法）
    ret = tonumber(ret) or tonumber(string.match(ret, "([+-]?%d+%.?%d*)E([+-]?%d+)"))
    if not ret then return nil, "Invalid data format" end
    return ret * scale
end


-- function DMM3458A.measureValue(cmdmode, unit, mode)
--     local agilent, par, cmd, unitEx = 1, 0, nil, nil
--     if string.upper(tostring(cmdmode)) == "CAUTO" then
--         cmd = "MEAS:CURR:DC?"
--         unitEx = "A"
--     elseif string.upper(tostring(cmdmode)) == "C10A" then
--         cmd = "MEAS:CURR:DC? 10A"
--         unitEx = "A"
--     elseif string.upper(tostring(cmdmode)) == "C3A" then
--         cmd = "MEAS:CURR:DC? 3A"
--         unitEx = "A"
--     elseif string.upper(tostring(cmdmode)) == "C1A" then
--         cmd = "MEAS:CURR:DC? 1A"
--         unitEx = "A"
--     elseif string.upper(tostring(cmdmode)) == "C1MA" then
--         cmd = "MEAS:CURR:DC? 1mA"
--         unitEx = "A"
--     elseif string.upper(tostring(cmdmode)) == "VAUTO" then
--         cmd = "MEAS:VOLT:DC?"
--         unitEx = "V"
--     elseif string.upper(tostring(cmdmode)) == "V10V" then
--         cmd = "MEAS:VOLT:DC? 10, 0.000001"
--         unitEx = "V"
--     else
--         error("3458A->>AgilentMeas:Unknown cmd")
--     end

--     if UnitUtil.isUnit(tostring(unit)) then
--         agilent = UnitUtil.convert_units(agilent, unitEx, unit)
--     else
--         error("3458A->>AgilentMeas:Unknown unit")
--     end
--     print("DMM3458A measureValue send cmd: " .. tostring(cmd))
--     if mode and string.find(string.upper(unit), "V") then
--         cmd = string.gsub(cmd, "DC", "AC")
--     end
--     self:setDetectString("E")
--     local ret = self:sendReceive(cmd, 3000)
--     ret, par = string.match(tostring(ret), "([+-]?%d.-)E([+-]?%d*)[\r\n]");
--     assert(ret ~= nil, "Read 34401 Error (Volt Data Format Error):\r\n" .. tostring(ret));
--     ret = tonumber(ret) * 10 ^ par;
--     ret = string.format("%.6f", ret * agilent);
--     return ret;
-- end


function DMM3458A.collectAC(count, outpath)
    -- 1. 配置 AC 测量模式
    self:writeString("VOLT:AC:RANGE AUTO\n")  -- 自动量程
    self:writeString("FILT ON\n")             -- 启用滤波（可选）
    
    -- 2. 设置高速采样参数（二进制模式）
    self:writeString("FORMAT REAL,64\n")      -- 二进制数据格式
    self:writeString("DIG:VOLT:SRATE 50000\n") -- 采样率（根据需求调整）
    self:writeString("DIG:VOLT:READ? " .. tostring(count) .. "\n")  -- 请求数据

    -- 3. 读取二进制数据（需解析）
    local ret = self:sendReceive("", 300000)  -- 超时时间根据采样率调整
    if not ret then
        return nil, "Failed to read data"
    end

    -- 4. 解析二进制数据（示例：假设返回 IEEE 754 双精度浮点数组）
    local data = {}
    for i = 1, count do
        local val = string.unpack(">d", ret, (i-1)*8 + 1)  -- 大端序解析
        table.insert(data, string.format("%.6f", val))
    end

    -- 5. 写入文件
    local fp = io.open(outpath, "w")
    if not fp then
        return nil, "Failed to open file: " .. outpath
    end
    fp:write("DMM_AC_DATA\n")  -- 文件头
    fp:write(table.concat(data, "\n"))  -- 每行一个数据点
    fp:close()
    return "done"
end

-- function DMM3458A.colloectAC(count, outpath)
--     self:setDetectString("\n")
--     self:writeString("SAMP:COUN " .. tostring(count) .. "\n")
--     local ret = self:sendReceive("READ?", 300000)
--     if ret then
--         ret = string.gsub(ret, " ", "")
--         ret = string.gsub(ret, "\n", "")
--         ret = string.gsub(ret, ",", "\n")
--     end
--     local fp = io.open(outpath, "w")
--     print("outpath:" .. outpath)
--     if fp then
--         fp:write("DMM\n" .. ret)
--         fp:flush()
--         fp:close()
--     else
--         print("dmm out file nil")
--     end
--     return "done"
-- end

function DMM3458A.setDCRange(range, mode)
    mode = mode or "VOLT"  -- 默认电压模式
    local cmd = (string.upper(mode) == "CURR") and "CURR:RANGE " or "VOLT:RANGE "
    self:writeString(cmd .. tostring(range) .. "\n")
end

-- function DMM3458A.setDCRange(range)
--     local cmd = "VOLT:RANGE " .. tostring(range) .. "\n"
--     self:writeString(cmd)
--     print("setDCRange:" .. cmd)
-- end

function DMM3458A.adjustRangeToMeas(point, unit)
    -- 参数校验
    unit = string.upper(tostring(unit))
    assert(unit:match("A$") or unit:match("V$"), "Unit must end with 'A' or 'V'")

    -- 单位转换表（扩展支持 nA/kV）
    local unitTab = {
        A = 1, MA = 1E-3, UA = 1E-6, NA = 1E-9, PA = 1E-12,
        V = 1, MV = 1E-3, UV = 1E-6, KV = 1E3
    }
    local baseUnit = unit:match("([A-Z]+)$")  -- 提取基础单位（如 "MA" -> "A"）
    assert(unitTab[baseUnit], "Unsupported unit: " .. unit)

    -- 转换为基本单位（A 或 V）
    local pointBase = math.abs(point) * unitTab[baseUnit]

    -- 自动选择量程
    local mode, range
    if unit:match("A$") then
        mode = "CURR"
        -- 3458A 电流量程档位：1e-6, 1e-3, 0.1, 1, 3
        if pointBase <= 1e-6 then
            range = 1e-6
        elseif pointBase <= 1e-3 then
            range = 1e-3
        elseif pointBase <= 0.1 then
            range = 0.1
        elseif pointBase <= 1 then
            range = 1
        else
            range = 3  -- 最大 3A
        end
    else
        mode = "VOLT"
        -- 3458A 电压量程档位：0.1, 1, 10, 100, 1000
        if pointBase <= 0.1 then
            range = 0.1
        elseif pointBase <= 1 then
            range = 1
        elseif pointBase <= 10 then
            range = 10
        elseif pointBase <= 100 then
            range = 100
        else
            range = 1000  -- 最大 1000V
        end
    end

    -- 设置量程并测量
    self:setDCRange(range, mode)
    local cmd = (mode == "VOLT") and "MEAS:VOLT? " .. range or "MEAS:CURR? " .. range
    local ret = self:sendReceive(cmd, 3000)
    ret = tonumber(ret) or tonumber(string.match(ret, "([+-]?%d+%.?%d*)E([+-]?%d+)"))
    assert(ret, "Measurement failed: " .. tostring(ret))

    -- 转换回原始单位
    local scale = unitTab[baseUnit] / unitTab[unit]
    ret = ret * scale
    print(string.format("DMM3458A.adjustRangeToMeas ret -> %.6f %s", ret, unit))
    return ret
end

-- function DMM3458A.adjustRangeToMeas( point,unit )
--     local measRange,measValue = 3,nil
--     local ret = nil
--     if string.find(string.upper(tostring(unit)),"A") then
--         local _unit = string.lower(unit)
--         local _point = math.abs(point)
--         local unitTab = {a = 1, ma = 1E-3, ua = 1E-6, v = 1, mv = 1E-3, uv = 1E-6}
--         _point = _point * unitTab[_unit]
--         measRange = _point + 0.005 + _point * 0.2
--         if measRange > 3 then
--             measRange = 3 
--         end
--         self:setDCRange(measRange)
--         ret = self:measureValue("CAUTO",unit)
--     else
--         measRange = (math.abs(point)+200)/1000.0
--         self:setDCRange(measRange)
--         ret = self:measureValue("VAUTO",unit)
--     end
--     print("DMM3458A.adjustRangeToMeas ret ---> "..ret)
--     return ret
-- end

return DMM3458A
