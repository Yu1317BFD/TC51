local json = require("dkjson")
local tc = require("TestContext.TestContext");

require("pathManager")
local time_utils = require("utils.time_utils")
local config_utils = require("utils.config_utils")
local TConfig = require("TestContext.TestConfig")
local Log = require("utils.LogFile")

package.path = package.path .. ";" .. JoinPath(JoinPath(CurrentDir(), "Driver"), "?.lua")
package.cpath = package.cpath .. ";" .. JoinPath(CurrentDir(),"Driver\\lib\\?.dll")

args = { uut=0, module=0, slots=1, file=".\\TesterConfig\\zmqports.json", dir=CurrentDir(), ehco=1, }
zmqConf = require("utils.ZmqConf")
zmqConf.load_zmq_port(args.file)

args.id = args.uut + args.module * args.slots
TConfig.GetTesterConfigInfo(args.id)

tc:GetFileHandle(args.module, args.uut);
-- df:GetFileHandle(args.module,args.uut);
tc:WriteStationName(args.chamber, args.module, args.uut);
tc:WriteStationStage(args.stage, args.module, args.uut);
print("Current chamber info:", args.module, args.uut, tostring(args.chamber), tostring(args.stage))
CONFIG = require("config.device_config")

print("===========This is debug test tool V1.0============")
local BLEObj = require("instrument.RF52832"):new("RF52832_deviceName")
local Oscilloscope = require("instrument.RigolDS12020Z"):new("DS12020Z_deviceName")
local DUT = require("instrument.DUT")
local FileUtil = require("utils.FileUtil")

-- local isOpen = BLEObj:open("COM3")
-- if isOpen then
--     -- DUT.scanDUTbyBLE()
--     DUT.connectDUTbyBLE()
-- else
--     print("open ble fail!!")
-- end

local isOpen = Oscilloscope:open("172.15.7.38:7600")
if isOpen then
    while true do
        local cmd = io.read()
        if cmd == "loop" then
            for i=1,100 do
                local bufferFile = "C:\\Users\\86178\\Desktop\\Treatment_Test_100%_Whole_0.txt"
                Oscilloscope:setBufferFilePath(bufferFile)
                Oscilloscope:writeString(":WAV:DATA?", 5000)
                Oscilloscope:waitForString(3000)
                Oscilloscope:readBufferFile()
                local data = FileUtil.ReadFile(bufferFile)
                print("===============================debug14")
                Oscilloscope:clearBuffer()
                print("===============================debug15")
                time_utils.delay(100)
            end
            print("loop done")
        elseif cmd == "exit" then
            break
        end
    end
else
    print("open Oscilloscope fail!!")
end



io.read()
