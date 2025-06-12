
local path = require("pl.path")

local devices = {modules_of_device = {}}

local prefix_path = "functions"

-- ===========================--
-- load devices 
-- ===========================--
function devices.get_modules_of_device(device_list)
    for _, device in ipairs(device_list) do

        local spliter, moduleName = string.match(device, ".+([%.:]+)(.+)")
        assert(spliter ~= nil, "device's name in devices.lua must be format of moduleName.func or moduleName:func")
        local file = device:gsub(":", ".")
        local m = require(file)
        assert(type(m) == "table", string.format("return value of require %s is not a table!!", file))

        if spliter == ":" then
            if m.nameList == nil then
                error("'nameList' is lost for module :" .. moduleName)
            end

            if m.new == nil or m.delete == nil then
                error("'new' or 'delete' function is lost for module :" .. moduleName)
            end

            for objName, deviceName in pairs(m.nameList) do
                devices.modules_of_device[objName] = m:new(deviceName);
            end
        else
            devices.modules_of_device[moduleName] = m
        end
    end
end

function devices.get_module_of_device(device_name)
    return devices.modules_of_device[device_name]
end

local function modules_common_func(modules, func)
    for _,m in pairs(modules) do
        if type(m[func]) == "function" then
            local ret, msg
            if m.new ~= nil then
                ret, msg = pcall(m[func],m)
            else
                ret, msg = pcall(m[func])
            end
            
            if not ret then
                error("error msg is: %s".. msg)
            end
        end
    end
end

--===========================--
-- do devices init 
--===========================--
function devices.init_devices()
    local func = "init"
    modules_common_func(devices.modules_of_device, func)
end


--===========================--
-- do devices self test 
--===========================--
function devices.device_self_test()
    local func = "self_test"
    modules_common_func(devices.modules_of_device, func)
end


--===========================--
-- clear devices buffer
--===========================--
function devices.clear_devices_buffer()
    local func = "clear_buffer"
    modules_common_func(devices.modules_of_device, func)
end


return devices