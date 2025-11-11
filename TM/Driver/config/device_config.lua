local config = {}
require("pathManager")
local tc = require("TestContext.TestContext");
local TConfig = require("TestContext.TestConfig");
local stationName = tc:GetStationName();
local stationStage = tc:GetStationStage();

config.POWERSEQUENCE_PATH = JoinPath(TConfig.LogPath,"XaiverDataLogger")
config.PROCESS_LOG_BASE = JoinPath(TConfig.LogPath,"Process_Log_Module"..args.module.."_Slot"..args.uut)
config.PROCESS_DEBUG    = JoinPath(config.PROCESS_LOG_BASE,"Debug_Step")
config.PROCESS_LOG_PATH = config.PROCESS_DEBUG--this folder will named with UUT_SN in call_back.lua

config.DEBUG_FLAG_PATH  = JoinPath(TConfig.ConfigPath,"Debug_Flag.json")
config.TEC_CONFIG_PATH  = JoinPath(TConfig.ConfigPath,"TecConfig.json")
config.ZMQ_DEFAULT_ADDRESS = "tcp://127.0.0.1";
local moudleKey = "module" .. tostring(args.module + 1)
local slotKey = "slot" .. tostring(args.id - args.module * args.slots + 1)
config.INS_ADDR = {
    -- SMU2901A_deviceName = "169.254.5.100:5025",
    -- DMM34470A_deviceName = "169.254.5.2:5025",
    -- visaSocket_deviceName = "127.0.0.1:2077",
    -- IT6402_deviceName = "192.168.121.100:30000",
    -- RF52832_deviceName = "COM3"
    -- RF52832_deviceName = "BLE01",
    -- IT6720_deviceName = "COM5",
    -- ECB_deviceName = "COM8",
    -- VSCreator_deviceName = "192.168.0.10:8500",
    -- DMM3058_deviceName = "COM1",
    -- DS12020Z_deviceName = "192.168.121.229:5555",
    -- ICATFT_deviceName = DEV_PORT_LIST[moudleKey][slotKey]["LED_ANALYSER_PORT"]
}


-- config.ARM_PORT = "COM6"
-- config.ARM_SETTING = "115200,n,8,1"

-- config.SST_PORT = "COM4"
-- config.SST_SETTING = "57600,n,8,1"


-- config.VISA_ADDR = { SMU2901B_deviceName = "192.168.1.33"}


-- config.MCB_ADDRESS     = "169.254.1.32"
-- config.MCB_PORT        = 7600

-- config.RPC_ADDRESS_BASE = {"169.254.1.32", "169.254.1.32", "169.254.1.32", "169.254.1.32"}
-- config.RPC_CLIENT_PORT = {7801, 7802, 7803, 7804}
-- config.MIX_VERSION = "7.0"

-- config.SMU_ADDRESS     = "192.168.1.14"
-- config.SMU_PORT        = 5025
-- config.SMU_PULSE_LEVEL = 20e-3--level of pulse
-- config.SMU_PULSE_NUM   = 100--number of pulse
-- config.SMU_PROX_NUM    = 2--extra pulse number for PROX
-- config.SMU_PULSE_WIDTH = 35e-6 --pulse width --changed by new config
-- config.SMU_TRIG_ADV    = 100e-6 --pulse width --changed by new config
-- config.SMU_PULSE_FREQ  = 40--frequency of pulse --changed by new config
-- config.SMU_LIST_DELAY  = 2e-3--frequency of pulse --changed by new config
-- config.SMU_CURR_MAX    = 1--the max current value that SMU output allowed.
-- config.SMU_VOLT_MAX    = 4--the max current value that SMU output allowed.
-- config.SMU_CURR_CAL    = 0--the max current value of power calibration--0 will diable calibration function

-- config.SMU_TRIGGER_DEALY = 105
-- config.SMU_PULSE_PERIOD  = 25
-- config.SMU_PULSE_INTERVAL= 70
-- config.SMU_COLLECT_TIME  = 210



function config.GetCurrentIP(key)
	-- body
	if key ~= nil and type(key) == "string" and config[key] then
		local oldIP = tostring(config[key]);
		local prefix,ip = string.match(oldIP,"(.+%.)(%d+)");
		return prefix..tostring(ip+args.uut);
	end
	return nil;
end

return config
