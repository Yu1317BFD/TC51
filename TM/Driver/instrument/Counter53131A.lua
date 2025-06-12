local TcpClient = require("console.TcpClient")
local Counter53131A = TcpClient:inherit()

function Counter53131A:connect(ip)
    self:open(ip, 5025)  -- 默认LAN端口5025
    self:writeString("*RST\n")  -- 复位仪器
    self:writeString("*CLS\n")  -- 清除状态
end


-- 频率测量
function Counter53131A:measureFreq(channel, gateTime)
    channel = channel or 1  -- 默认通道1
    gateTime = gateTime or 0.1  -- 默认闸门时间0.1秒
    self:writeString(string.format("CONF:FREQ %d,(@%d)\n", gateTime, channel))
    self:writeString("FREQ:GATE:TIME " .. gateTime .. "\n")
    local freq = self:sendReceive("READ?", 3000)
    return tonumber(freq)
end


-- 时间间隔测量
function Counter53131A:measureTimeInterval(ch1, ch2)
    self:writeString(string.format("CONF:TINT (@%d),(@%d)\n", ch1, ch2))
    local tInt = self:sendReceive("MEAS:TINT?", 3000)
    return tonumber(tInt)
end


-- 设置触发电平
function Counter53131A:setTriggerLevel(channel, level)
    self:writeString(string.format("TRIG%d:LEV %f\n", channel, level))
end

-- 启用高分辨率模式
function Counter53131A:enableHighRes()
    self:writeString("CALC2:AVER:STAT ON\n")  -- 开启平均模式
    self:writeString("CALC2:AVER:COUN 10\n")  -- 10次平均
end


-- 数据采集(批量读取)
function Counter53131A:collectData(count, outFile)
    self:writeString("FORMAT ASCII\n")  -- ASCII格式数据
    self:writeString("SAMP:COUN " .. count .. "\n")
    local data = self:sendReceive("FETCH?", 5000)  -- 超时5秒
    -- 保存到文件
    local file = io.open(outFile, "w")
    if file then
        file:write(data)
        file:close()
    end
    return data
end