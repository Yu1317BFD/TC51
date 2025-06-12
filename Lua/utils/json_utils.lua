print("< _Json_utils_ > Load utils.json_utils.lua ...")

local _Json_utils_ = {};

local json = require "dkjson"

function _Json_utils_.updateJsonConfigFile(SourceFile,TargetFile)
    -- body
    -- path = tostring(string.match(path, "(.+)\\")).."\\"..filename
    -- os.execute("mkdir C:\\vault\\Intelli_Config");
    
    local fp = io.open(SourceFile,"r");
    local json_info_data = "";
    if fp then
        json_info_data = fp:read("*a")
        fp:close()
        if json_info_data == nil or #json_info_data == 0 then
            json_info_data = "";
        end
    end

    fp = io.open(TargetFile,"r");
    local config_info_data = "";
    if fp then
        config_info_data = fp:read("*a")
        fp:close()
        if config_info_data == nil or #config_info_data == 0 then
            config_info_data = "";
        end
    end

    json_info_data    = json.decode(json_info_data);
    config_info_data = json.decode(config_info_data);

    if json_info_data == nil or type(json_info_data) ~= "table" then
        json_info_data = {};
    end

    if config_info_data == nil or type(config_info_data) ~= "table" then
        config_info_data = {};
    end

    local write_flag = false;
    for k,v in pairs(json_info_data) do
        if config_info_data[k] == nil then
        	print("add config file item k,v : ",k,v)
            config_info_data[k] = v;
            write_flag = true;
        end
    end

    if write_flag then 
        local str = json.encode(config_info_data);
        local writefp = io.open(TargetFile,"w");
        if writefp then
            writefp:write(tostring(str));
            writefp:flush();
            writefp:close();
        end
    end

    return config_info_data;
end

function _Json_utils_.readJsonFile(path,key)

    local json_fp = io.open(path,"r");
    if json_fp then
        local tmp = json_fp:read("*all");
        json_fp:close();
        tmp = json.decode(tostring(tmp)); 
        if tmp and type(tmp) == "table" then
            return tmp[key];
        end
    end

    return nil;
end

function _Json_utils_.readJsonFile_Ex(path,key_table)

    local json_fp = io.open(path,"r");
    if json_fp then
        local ret_tab = {};
        local tmp = json_fp:read("*all");
        json_fp:close();
        tmp = json.decode(tostring(tmp)); 
        if tmp and type(tmp) == "table" then
            for k,v in pairs(key_table) do
                -- print(k,v)
                ret_tab[v] = tmp[v];
            end
            return ret_tab;
        end
    end

    return nil;
end

function _Json_utils_.readJsonTable(path)

    local json_fp = io.open(path,"r");
    if json_fp then
        local ret_tab = {};
        local tmp = json_fp:read("*all");
        json_fp:close();
        ret_tab = json.decode(tostring(tmp)); 
        if ret_tab and type(ret_tab) == "table" then
            return ret_tab;
        else
            return nil;
        end
    end

    return nil;
end

function _Json_utils_.writeJsonFile(path,key,value)
    local json_fp = io.open(path,"r");
    if json_fp then
        local tmp = json_fp:read("*all");
        json_fp:close();
        tmp = json.decode(tostring(tmp)); 
        if not (tmp and type(tmp) == "table") then
            tmp = {};
        end
        tmp[key] = value;

        json_fp = io.open(path,"w");
        if json_fp then
            json_fp:write(json.encode(tmp));
            json_fp:flush();
            json_fp:close();
            return true;
        end
    end

    return false,"write json file key: "..tostring(key).." value: "..tostring(value).." to path '"..tostring(path).."' fail";
end

function _Json_utils_.writeJsonFile_Ex(path,key_value)
    local json_fp = io.open(path,"w");
    if json_fp then
        if key_value and type(key_value) == "table" then
            json_fp:write(json.encode(key_value));
            json_fp:flush();
            json_fp:close();
            return true;
        end
    end

    return false,"write json file to path '"..tostring(path).."' fail";
end

function _Json_utils_.isExist(path)
    local fp = io.open(path,"r");
    if fp then
        fp:close();
        return true;
    else
        return false;
    end
end

print("< _Json_utils_ > Load utils.json_utils.lua successful")

return _Json_utils_;
