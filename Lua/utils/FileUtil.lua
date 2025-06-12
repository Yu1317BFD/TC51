print("< FileUtil > Load FileUtil.lua ...")

local _FileUtil_ = {}
local plPath = require("pl.path")
require "pathManager"

function _FileUtil_.ReadFile(path)
    local f = io.open(path, "r")
    if f == nil then
        return nil
    end
    local ret = f:read("*all")
    f:close()
    return ret
end

function _FileUtil_.ReadFileByCat(path)
    local f = io.popen("cat " .. "\"" .. path .. "\"")
    if f == nil then
        return nil
    end
    local ret = f:read("*all")
    f:close()
    return ret
end

function _FileUtil_.WriteFile(path, content, mode)
    if mode == nil then
        mode = "w"
    end
    local file = io.open(path, mode)
    if file then
        file:write(content)
        file:flush();
        file:close()
        return true
    end
    return false
end

function _FileUtil_.Exist(path)
    return plPath.isdir(path) or plPath.isfile(path);
end

function _FileUtil_.MakeNDir(folder)
    local spliter = "/";
    if plPath.is_windows then
        spliter = "\\";
    end

    local pathContent = {};
    for v in string.gmatch(folder .. spliter, "(.-)" .. spliter) do
        pathContent[#pathContent + 1] = v;
    end

    -- for i,v in ipairs(pathContent) do
    --  print(i,v)
    -- end

    if #pathContent < 2 then
        print("MakeNDir: invalid folder path");
        return false;
    end

    local nowPath = pathContent[1];
    for i = 2, #pathContent do
        nowPath = nowPath .. spliter .. pathContent[i];
        -- print("plPath.isdir(nowPath)",plPath.isdir(nowPath))
        if not plPath.isdir(nowPath) then
            -- print("mkdir result:",os.execute("mkdir ".."\""..nowPath.."\""));
            if 0 ~= os.execute("mkdir " .. "\"" .. nowPath .. "\"") then
                return false;
            end
        end
    end

    return true;
end

function _FileUtil_.RemoveFileOrFolder(path)
    if not _FileUtil_.Exist(path) then
        return true;
    end

    local FolderFlag = " -r";
    if plPath.isfile(path) then
        FolderFlag = "";
    end

    return (0 == os.execute("rm" .. FolderFlag .. " \"" .. path .. "\""));
end

function _FileUtil_.RenameFileOrFolder(path, newName)
    if (not plPath.isdir(path)) and (not plPath.isfile(path)) then
        return false;
    end

    local newPath = newName
    if not plPath.isabs(newName) then
        local currDir = deleteLastPathComponent(path);
        newPath = JoinPath(currDir, newName);
    end

    -- print("RenameFileOrFolder",newPath)
    return os.rename(path, newPath), newPath;
end

function _FileUtil_.ZipFileOrFolder(path, toFolder)
    if (not plPath.isdir(path)) and (not plPath.isfile(path)) then
        return false;
    end

    if toFolder and (not plPath.isdir(toFolder)) then
        return false;
    end

    local currDir = deleteLastPathComponent(path);
    local folderName = lastPathComponent(path);
    local newFolder = folderName;
    if toFolder then
        newFolder = JoinPath(toFolder, folderName);
    end

    local FolderFlag = " -r";
    if plPath.isfile(path) then
        FolderFlag = "";
    end
    return (0 ==
               os.execute(
                   "cd \"" .. currDir .. "\";zip" .. FolderFlag .. " -q \"" .. newFolder .. "\".zip " .. "\"" ..
                       folderName .. "\""));
end

-- _FileUtil_.ZipFileOrFolder("/vault/DCSD/0x14344000","/vault");

function _FileUtil_.CopyFileOrFolder(sourcePath, destPath)
    if not _FileUtil_.Exist(sourcePath) then
        return false
    end
    if plPath.is_windows then
        return (0 == os.execute("copy ".."\""..sourcePath.."\" ".."\""..destPath.."\""))
    end
    return (0 == os.execute("cp -r /Y ".."\""..sourcePath.."\" ".."\""..destPath.."\""))

end

print("< FileUtil > Load FileUtil.lua Success")
return _FileUtil_
