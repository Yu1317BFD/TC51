local common_python = {}
require("pathManager")
print("< common_python > Load common_python.lua ...")

-- 设置scanner.py的绝对路径
-- local script_dir = debug.getinfo(1, "S").source:match("@(.*[/\\])") or "./"
local scanner_path = JoinPath(JoinPath(CurrentDir(), "Tools"), "scanner.py")
-- local scanner_path = script_dir .. "scanner.py"

function common_python.getScanBarcode(timeout)
    -- timeout传入ms 会转成s
    local command
    if timeout and type(timeout) == "number" and timeout > 0 then
        command = string.format('python "%s" %d', scanner_path, timeout)
    else
        command = string.format('python "%s"', scanner_path)
    end

     -- 使用io.popen执行命令并读取输出
    local handle = io.popen(command)
    local result = handle:read("*l")  -- 读取一行
    handle:close()

    -- 处理结果：如果结果是空字符串，说明超时或取消，我们可以返回nil或者空字符串
    if result == "" then
        return nil
    end
    return result
end


return common_python