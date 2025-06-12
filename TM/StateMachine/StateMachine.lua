#!/usr/bin/env lua

local zmq = require("lzmq")
local zpoller = require("lzmq.poller")
local zthreads = require("lzmq.threads")
-- local ztimer  = require("lzmq.timer")
local json = require("dkjson")
local lapp = require("pl.lapp")
local path = require("pl.path")
local time_utils = require("utils.time_utils")
local smPipe = require("utils.EnginePub")
local TConfig = require("TestContext.TestConfig")

require("logging.file")
require("utils.zhelpers")
require("pathManager")

package.cpath = package.cpath .. ";" .. JoinPath(JoinPath(JoinPath(CurrentDir(), "Driver"), "lib"), "?.dll")

io.stdout:setvbuf("no")

local __VERSION__ = "3.1.0 updated on 2017-09-31"
local currPath = CurrentDir()
AddModuleSearchPath(arg[0])

args = require("ParseArgu")

-- load zmq port config
zmqConf = require("utils.ZmqConf")
zmqConf.load_zmq_port(args.file)

TConfig.GetTesterConfigInfo(args.module)
-- local SMLogPath = TConfig.LogPath.. "\\" .. TConfig.LogPrefix .. "_StateMachineLog_%s.txt";
local SMLogPath = JoinPath(TConfig.LogPath,"StateMachineLog_Module"..tostring(args.module)..os.date("_%Y-%m-%d"));
logger = logging.file(SMLogPath,os.date("%Y-%m-%d"));
logger:setLevel(logging.INFO)

Global_Print = print;
print = function(...)
    Global_Print(...);
    local logStr = "";
    for i, v in ipairs({...}) do
        -- print(i,v)
        logStr = logStr .. " " .. tostring(v);
    end
    logger:info(logStr);
end


function PrintVersion()
	print("*************************************************************************")
	print("         State Machine version is " .. __VERSION__)
	print("         ZMQ version is ", zmq.version(true))
	print("*************************************************************************")
end

PrintVersion(__VERSION__)

local ctx = zmq.context()
zthreads.set_context(ctx)

-- Start HB thread
local watchdog_thread, pipe = require("HB").HeartBeat(ctx, zmqConf.get_addr("STATEMACHINE_HEARTBEAT_ADDR", "SM_PUB", args.module, 1, 0)) 
smPipe.pipe = pipe
watchdog_thread:start(true, false)


local fixtureSM = require("FixtureSM")
sm = fixtureSM:new()
sm:CreateFixture(ctx, smPipe, args)
sm:InitSM()

project = require("Project")
project.Init(ctx, args)

local server = require("Server"):New(ctx, args)
server:RegisterSocketsHandler()
server:Run()



