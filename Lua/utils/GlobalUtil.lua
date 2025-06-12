-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libGlobalUtil2Lua")
print("load libGlobalUtil2Lua.dylib")
local GlobalUtil = {}
GlobalUtil.RAMUsageInfo = {}
GlobalUtil.DiskUsageInfo = {}

function GlobalUtil.getOSInfo()
    return libGlobalUtil2Lua.getOSInfo()
end

function GlobalUtil.floatConversion(value)
    return libGlobalUtil2Lua.floatConversion(value)
end

function GlobalUtil.floatToNumber(strValue)
    return libGlobalUtil2Lua.floatToNumber(strValue)
end

function GlobalUtil.getMemStatus()
    GlobalUtil.RAMUsageInfo = {}
    local memUsage = libGlobalUtil2Lua.getMemStatus()
    if memUsage then
        print("RAM usage :",memUsage)
        local userCanUse, totalRAM, usedRAM = memUsage:match("(%d+),(%d+),(%d+)")
        GlobalUtil.RAMUsageInfo["TOTAL_SPACE"] = tonumber(totalRAM) or 0 -- units: KB
        GlobalUtil.RAMUsageInfo["FREE_SPACE"] = tonumber(usedRAM) or 0 -- units: KB
        GlobalUtil.RAMUsageInfo["USED_SPACE"] = GlobalUtil.RAMUsageInfo["TOTAL_SPACE"] - GlobalUtil.RAMUsageInfo["FREE_SPACE"] -- units: KB
        return GlobalUtil.RAMUsageInfo
    else
        return nil
    end
end

function GlobalUtil.getDiskStatus(diskName)
    GlobalUtil.DiskUsageInfo = {}
    local diskUsage = libGlobalUtil2Lua.getDiskStatus(diskName..":")
    if diskUsage then
        print("Disk "..diskName.."usage :" .. diskUsage)
        local userCanUse, totalUsage, usedUsage = diskUsage:match("(%d+),(%d+),(%d+)")
        GlobalUtil.DiskUsageInfo.TOTAL_SPACE = tonumber(totalUsage) or 0 -- units: Byte
        GlobalUtil.DiskUsageInfo.FREE_SPACE = tonumber(usedUsage) or 0 -- units: Byte
        GlobalUtil.DiskUsageInfo.USED_SPACE = GlobalUtil.DiskUsageInfo.TOTAL_SPACE - GlobalUtil.DiskUsageInfo.FREE_SPACE -- units: Byte
        return GlobalUtil.DiskUsageInfo
    else
        return nil
    end
end

if (...) == nil then
    print("OsInfo:",GlobalUtil.getOSInfo())
    print("strValue:",GlobalUtil.floatConversion(8.43))
    print("floatValue:",GlobalUtil.floatToNumber("0x4106E148"))

    local RAMUsageInfo = GlobalUtil.getMemStatus()
    if RAMUsageInfo then
        for k,v in pairs(RAMUsageInfo) do
            print("RAMUsageInfo",k,v)
        end
    end

    local DiskUsageInfo = GlobalUtil.getDiskStatus("C")
    for k,v in pairs(DiskUsageInfo) do
        print("DiskUsageInfo",k,v)
    end
end

return GlobalUtil
