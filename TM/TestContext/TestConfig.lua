local TestConfig = {}
local JsonUtil = require("utils.JsonUtil")
-- require "pathManager"
local json = require("dkjson")
require("pathManager")
local testconfigpath = deleteLastPathComponent(CurrentDir()).."\\TM\\TesterConfig\\TesterMsgConfig.json"
print(testconfigpath)

TestConfig.LogPath     = "C:\\vault\\intelli_log"
TestConfig.ProjectName = ""
TestConfig.RoomName    = ""
TestConfig.LineName    = ""
TestConfig.TesterName  = ""
TestConfig.TesterIndex = 0
TestConfig.LogPrefix   = ""
TestConfig.LogValidDay = 5
TestConfig.ConfigPath  = JoinPath(JoinPath("C:","vault"),"Intelli_Config")

local function getLogBaseFolder()
    local file = io.open(testconfigpath,"r")
    local content = file:read("*a")
    local testconfig = json.decode(content)
    file:close()
    print(testconfig["LogPath"])
    TestConfig.LogPath = testconfig["LogPath"]
    -- return testconfig["LogPath"]
end


getLogBaseFolder()

local global_config_path = JoinPath(TestConfig.ConfigPath,"TesterConfig.json");
function TestConfig.GetTesterConfigInfo(slot)
	local TesterConfigData = JsonUtil.readJsonTable(global_config_path)
	if TesterConfigData then
		for k,v in pairs(TesterConfigData) do
			TestConfig[k] = v
		end
		print("\t< ProjectName,RoomName,LineName,TesterName,LogValidDay> :",TestConfig.ProjectName,TestConfig.RoomName,TestConfig.LineName,TestConfig.TesterName,TestConfig.LogPath,TestConfig.LogValidDay);
	end
	
	if TestConfig.TesterName then
		TestConfig.TesterIndex = (string.match(TestConfig.TesterName,"(%d+)") or 0) + slot;
	end
	TestConfig.LogPrefix = TestConfig.ProjectName .. "_" .. TestConfig.RoomName .. "_" .. TestConfig.LineName .. string.format("%02d",TestConfig.TesterIndex)
	return TestConfig
end

local defaultConfigPath = JoinPath(JoinPath(CurrentDir(),"TesterConfig"),"TesterConfig.json")
JsonUtil.updateJsonContext(defaultConfigPath, global_config_path)
return TestConfig
