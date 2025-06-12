local CsvReport = {}
local FileUtil = require("utils.FileUtil")
local path = require("pl.path")
local TEST_TIME = tostring(os.date("%Y-%m-%d-%H-%M-%S", os.time()));
local LOG_PATH = "c:\\vault\\Cal_Data"

local Title_Table = {

    DAC = {
        CAL = "step,DAC SET(adc_unit),DAC SET After(adc_unit),Aglient Read(agilent_unit),diff(DAC SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,DAC SET(adc_unit),DAC SET After(adc_unit),Aglient Read(agilent_unit),diff(DAC SET - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },

    CAL_NA = {
        CAL = "step,CAL_NA SET(adc_unit),CAL_NA SET After(adc_unit),Aglient Read(agilent_unit),diff(CAL_NA SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,CAL_NA SET(adc_unit),CAL_NA SET After(adc_unit),Aglient Read(agilent_unit),diff(CAL_NA SET - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },

    ADC = {
        CAL = "step,ADC READ(adc_unit),ADC READ After(adc_unit),Aglient Read(agilent_unit),diff(ADC READ After - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,ADC READ(adc_unit),ADC READ After(adc_unit),Aglient Read(agilent_unit),diff(ADC READ After - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },
    ELOAD = {
        CAL = "step,ELOAD READ(adc_unit),ELOAD READ After(adc_unit),Aglient Read(agilent_unit),diff(ELAOD SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,ELOAD READ(adc_unit),ELOAD READ After(adc_unit),Aglient Read(agilent_unit),diff(ELOAD READ After - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },
    CURRENT = {
        CAL = "step,CURRENT READ(adc_unit),CURRENT READ After(adc_unit),Aglient Read(agilent_unit),diff(CURRENT SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,CURRENT READ(adc_unit),CURRENT READ After(adc_unit),Aglient Read(agilent_unit),diff(CURRENT READ After - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },
    AC = {
        CAL = "step,AC SET(adc_unit),AC SET After(adc_unit),Aglient Read(agilent_unit),diff(AC SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,AC READ(adc_unit),AC READ After(adc_unit),Aglient Read(agilent_unit),diff(AC READ After - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    },
    FREQ = {
        CAL = "step,FREQ SET(adc_unit),FREQ SET After(adc_unit),Aglient Read(agilent_unit),diff(FREQ SET - Aglient)agilent_unit,Precision(‰)\r\n",
        CHECK = "step,FREQ READ(adc_unit),FREQ READ After(adc_unit),Aglient Read(agilent_unit),diff(FREQ READ After - Aglient)agilent_unit,Precision(‰),limit Low(precision1‰-precision2agilent_unit),limit High(precision1‰+precision2agilent_unit),pass/fail\r\n"
    }
}

function CsvReport.SetTestTime(time)
    TEST_TIME = time;
    -- body
end

-- channel: 单板SN/夹具FixtureID
-- calType: 校准类型
-- titleType: 表头类型
function CsvReport.mkdir(channel, calType, logname, titleType, unit, calorcheck, precision1, precision2)
    local lognameEx = logname
    if logname == nil then
        lognameEx = calType
    end
    local dir_path = LOG_PATH .. "\\" .. channel .. "\\" .. calType
    local file_Path = dir_path .. "\\" .. lognameEx .. "_" .. calorcheck .. "_" .. TEST_TIME .. ".csv"

    local title = Title_Table[titleType][string.upper(calorcheck)]
    if title == nil then
        title = Title_Table["DAC"][string.upper(calorcheck)]
    end
    title = string.gsub(title, "adc_unit", unit)
    title = string.gsub(title, "agilent_unit", unit)
    if calorcheck == "check" then
        print("dir debug")
        title = string.gsub(title, "precision1", tostring(precision1))
        title = string.gsub(title, "precision2", tostring(precision2))
    end
    if not path.isdir(dir_path) then
        MakeNFolder(dir_path);
        print("mkdir "..dir_path.." successful")
    end
    local f = io.open(file_Path, 'r')
    if f then
        f:close()
    else
        FileUtil.WriteFile(file_Path, title)
    end
    return tostring(file_Path)
end

return CsvReport
