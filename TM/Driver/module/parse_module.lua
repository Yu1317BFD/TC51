local __VERSION__ = "V5"
-- 'V5'
-- parseResponse(DeviceName,cmd,response,unit) remove parameter of sequence
-- cmd.lua parse_function support parameter(result,cmd,response),
-- as result is the vaule of matched string by parser.
-- response is the strings of the raw log. 
-- 'V4'
-- add file match by using API:
-- set_last_diags(DeviceName,diags_cmd,diags_response)
-- parse_diags_by_key(DeviceName,key)
-- 'V3'
-- remove the calculator as it is repeated with common functions.
-- for some response is same with match string,just return --PASS--
-- 'V2'
-- add default_key for table parse with a default key
-- replace the \r\n to \\r\\n
local _parse_ = {}
---------- parse module for cmd.lua files -------- 
local DeviceName = "ZYNQ"
local cmd_parse_tab = {}
cmd_parse_tab[DeviceName] = nil
local default_pass_match = {}
default_pass_match[DeviceName] = "DONE"
local default_value_match = {}
default_value_match[DeviceName] = "([+-]?%d*%.?%d*)%s*"
local _PARSE_KEY_MATCH_ = {}
_PARSE_KEY_MATCH_[DeviceName] = "(.+)"
local convert_units = require("utils.sequence_utils").convert_units
function _parse_.init(DeviceName, cmd_tab, pass_match, value_match, key_match)
    if tostring(type(cmd_tab)) == "table" then
        cmd_parse_tab[DeviceName] = cmd_tab
    else
        error("Accept a tab for get parse string")
    end
    if pass_match then
        default_pass_match[DeviceName] = pass_match
    end
    if value_match then
        default_value_match[DeviceName] = value_match
    end
    if key_match then
        _PARSE_KEY_MATCH_[DeviceName] = key_match
    end
    return true
end

local function replace_special_char(txt)
    txt = tostring(txt)
    txt = string.gsub(txt, "%(", "%%(")
    txt = string.gsub(txt, "%)", "%%)")
    txt = string.gsub(txt, "%-", "%%-")
    txt = string.gsub(txt, "%+", "%%+")
    txt = string.gsub(txt, "%.", "%%.")
    txt = string.gsub(txt, "%[", "%%[")
    txt = string.gsub(txt, "%]", "%%]")
    txt = string.gsub(txt, "<.->", ".-")
    return txt;
end
local function get_parse_str(table_name, cmd_str)
    if table_name == nil then
        error("PARSE MODULE ERR:Need a cmd table input,Please init parse_module.")
    end
    local ret, fun, default_key
    local function search_cmd_table(table_name, cmd_str)
        for k, v in pairs(table_name) do
            if tostring(type(v)) == "table" then
                search_cmd_table(v, cmd_str)
            else
                if tostring(type(v)) == "string" then
                    v = replace_special_char(v)
                    if string.find(cmd_str, v) == 1 and v ~= "" then
                        ret = table_name.parse_str
                        if table_name.fun then
                            fun = table_name.fun
                        end
                        if table_name.default then
                            default_key = table_name.default
                        end
                        return true
                    else
                        break
                    end
                end
            end
        end
        return false
    end
    search_cmd_table(table_name, cmd_str)
    return ret, fun, default_key
end

local function response_to_result(response, delimt, unit, DeviceName)
    local result, f_unit = string.match(tostring(response), delimt)
    if f_unit ~= nil and unit ~= nil and (string.sub(f_unit, -1, -1) == string.sub(unit, -1, -1)) then
        result = convert_units(result, f_unit, unit, 10)
    end
    if result == delimt then
        result = "--PASS--"
    end
    if result == nil then
        result = "--FAIL--"
    end
    return result
end

local parse_tab = {}
local response_buff = ""
local last_cmd = ""
local parse_function = nil
function _parse_.parseResponse(DeviceName, cmd, response, unit)
    -- response = string.gsub(response,"\r","\\r")
    -- response = string.gsub(response,"\n","\\n")
    local my_parse, fun_name, default_key = get_parse_str(cmd_parse_tab[DeviceName], cmd)
    parse_function = fun_name
    local delimt = ""
    if my_parse == nil or my_parse == "" then
        if unit ~= nil and unit ~= "" then
            delimt = default_value_match[DeviceName]
        else
            delimt = default_pass_match[DeviceName]
        end
    elseif tostring(type(my_parse)) == "table" then
        parse_tab = my_parse
        response_buff = response
        last_cmd = cmd
        if default_key and parse_tab[default_key] then
            delimt = parse_tab[default_key]
        else
            delimt = default_pass_match[DeviceName]
        end
    else
        delimt = my_parse
    end
    local result = response_to_result(response, delimt, unit, DeviceName)
    result = string.gsub(result, "[\r\n]*", "")
    if parse_function then
        return parse_function(result, cmd, response)
    else
        return result or "--FAIL--" .. response
    end
end

function _parse_.getValueByKey(DeviceName, key, unit)
    if string.match(key, _PARSE_KEY_MATCH_[DeviceName]) then
        local match_key = string.match(key, _PARSE_KEY_MATCH_[DeviceName])
        local delimt = ""
        if parse_tab[match_key] == nil or parse_tab[match_key] == "" then
            error("PARSE MODULE ERR:match_key <" .. match_key .. "> is not in parse table for command <" .. last_cmd ..
                      "> !!!")
        else
            delimt = parse_tab[match_key]
        end
        local result = response_to_result(response_buff, delimt, unit, DeviceName)
        if parse_function then
            return parse_function(result, last_cmd, response_buff)
        else
            return result or "--FAIL--" .. response_buff
        end
    else
        error("PARSE MODULE ERR:error match_key format for parameter <" .. key .. ">")
    end
end

------- parse module for match file -------

local _last_diags_cmd_ = {}
local _last_diags_response_ = {}
local AllDeviceTemplatePatternTable = {}
local TemplatePatternTable
local _PDCA_KEY_MATCH_ = "{{(.-)}}"

local function parse_template_file(diags_command)
    local fileName = diags_command .. ".txt"
    local file = io.open(CONFIG.TEMPLATE_PATH .. fileName)
    if (file == nil) then
        file = io.open(CONFIG.TEMPLATE_ROOT_PATH .. fileName)
    end
    if (file) then
        local keyTable = {}
        local patternTable = {}
        local str = file:read("*a")
        file:close()

        for key in string.gmatch(str, _PDCA_KEY_MATCH_) do -- {{Phosphorus_ASIC_odr}}, delete {{}}
            table.insert(keyTable, key)
        end
        local strMatch = ""
        local sig = 1
        for i = 1, #keyTable do
            st, ed = string.find(str, "{{" .. keyTable[i] .. "}}", sig)
            txt = string.sub(str, sig, st - 1)
            txt = replace_special_char(txt)

            local endStr = string.sub(str, ed + 1, ed + 1)
            endStr = replace_special_char(endStr)
            local endStr2 = string.sub(str, ed + 2, ed + 2)

            if (endStr2 ~= "{") then
                endStr2 = replace_special_char(endStr2)
            else
                endStr2 = ""
            end

            matchTmp = strMatch .. txt .. "%s*(.-)%s*" .. endStr .. endStr2 -- string.sub(str, ed+1, ed+1)
            strMatch = strMatch .. txt .. "%s*.-" .. endStr -- string.sub(str, ed+1, ed+1)
            patternTable[keyTable[i]] = matchTmp -- patternTable={"ABC"="xxxx(.-)",...}, "ABC", there is no "{{}}""
            sig = ed + 2
        end

        TemplatePatternTable[diags_command] = patternTable -- {"file.txt" = {key="..."}, ...} key has no {{}}

    else
        error("Failed to open template file: " .. fileName)
    end

    return TemplatePatternTable
end

function _parse_.set_last_diags(DeviceName, diags_cmd, diags_response)
    if DeviceName and diags_cmd then
        _last_diags_cmd_[DeviceName] = diags_cmd
        _last_diags_response_[DeviceName] = diags_response
        AllDeviceTemplatePatternTable[DeviceName] = {}
        TemplatePatternTable = AllDeviceTemplatePatternTable[DeviceName]
        return true
    else
        return false
    end
end

function _parse_.parse_diags_by_key(DeviceName, key) -- params = {fileName, keyName} --In keyName, including {{}}
    local diags_command = _last_diags_cmd_[DeviceName] -- diags_command global variant, changed by diags function
    local last_diags_response = _last_diags_response_[DeviceName]
    local keyName = string.match(key, _PDCA_KEY_MATCH_) or key -- {{Phosphorus_ASIC_odr}},delete {{}}
    if string.match(diags_command, "%:\\") then
        diags_command = string.gsub(diags_command, "%:\\", " ")
    end
    if keyName == nil or keyName == "" then
        error("Invalid match key name or format for key: " .. tostring(key))
    end

    if TemplatePatternTable[diags_command] == nil then
        parse_template_file(diags_command)
    end
    if TemplatePatternTable[diags_command] == nil then
        error("Template doesn’t exist for command: " .. diags_command)
    end
    if TemplatePatternTable[diags_command][keyName] == nil then
        error("Match key '" .. keyName .. "' does not exist for command: " .. diags_command)
    end
    local value = string.match(last_diags_response, TemplatePatternTable[diags_command][keyName])
    if value == nil then
        local logpath = "/vault/Intelli_log/parse_fail_log.txt"
        local file = io.open(logpath, "a+")
        file:write(os.date("%Y-%m-%d_%H:%M:%S : match string[") ..
                       tostring(TemplatePatternTable[diags_command][keyName]) .. "]end" .. "\r\n\r\n")
        file:write(os.date("%Y-%m-%d_%H:%M:%S : last_diags_response[") .. tostring(last_diags_response) .. "]end" ..
                       "\r\n\r\n")
        file:close()
        value =
            "--FAIL--ERRCODE[-11]Could not capture variable for '" .. keyName .. "' for command: " .. diags_command ..
                " DUT Got:" .. string.gsub(tostring(last_diags_response), "[\r\n]+", " ") .. ", Match Sting:" ..
                tostring(TemplatePatternTable[diags_command][keyName])
    end
    value = string.gsub(tostring(value), "[\r\n]", "")
    return value
end

return _parse_

