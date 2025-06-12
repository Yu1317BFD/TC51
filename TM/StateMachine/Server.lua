
local zmq = require("lzmq")
local zpoller = require("lzmq.poller")
local zthreads = require("lzmq.threads")
local ztimer  = require("lzmq.timer")
local json = require("dkjson")
local tc = require("TestContext.TestContext");
-- local df = require("TestContext.DebugFlag");

local fixtureSM = require("fixtureSM")
local project = require("Project")
local common = require("SMCommon")

local server = {singleFlag = false}


function server:CheckAllFlag()
    for _,uut in ipairs(self.uuts) do
        if uut.flag == false then
            return false
        end
    end

    return true
end

function server:ClearAllFlag()
    for _,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            uut.flag = false
        end
    end
end

function server:ClearAllSN()
    for _,uut in ipairs(self.uuts) do
        uut.uutSN = ""
        uut.socketSN = ""
    end
end

function server:SetUutSN(slotNum, SN)
    self.uuts[slotNum].uutSN = SN
end

function server:SetSocketSN(slotNum, SN)
    self.uuts[slotNum].socketSN = SN
end

function server:HandleSetUutSNMsg(json_obj)

    for _,item in pairs(json_obj) do
        slotNum = tonumber(item.uutNum)
        if slotNum < 0 or slotNum >= self.uuts.n then
            logger:error("slot number %d is wrong in \"setsn\" msg", slotNum)
            
            return false
        end

        self:SetUutSN(slotNum + 1, item.SN)
        if item.SocketSN then
            self:SetSocketSN(slotNum + 1, item.SocketSN)
        end

        local uut = self.uuts[slotNum + 1]

        uut.uutEnable = item.Enable ~= false;
        uut.flag = not uut.uutEnable 
    end

    return true
end

function server:SendAbortToSeq()
    self.stopLoopFlag = true
    if self.loopInfo.totalLoopTimes > 1 then
        sm:SetLoopTestFlag(false)
    end

    if not self.testingFlag then
        return;
    end

    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            local msg = common.generateReqMsg("abort")
            print("SM send abort msg: ", msg," to Sequencer ", i - 1)
            uut.seqReq:send(msg)
        end
    end

    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            local resp = uut.seqReq:recv()
            print("SM receive msg: ", resp," from Sequencer ", i - 1)
        end
    end

    self.testingFlag = false;

end

function server:SendLoadToSeq(path)
    local isLoaded = true;
    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            local msg = common.generateReqMsg("load",{path})
            print("SM send load msg: ",msg," to Sequencer ", i - 1)
            uut.seqReq:send(msg)
        end
    end

    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            local resp = uut.seqReq:recv()
            if not string.find(tostring(resp),"has been loaded") then
                isLoaded = false;
                print("Load test script fail, SM receive msg: ",resp," from Sequencer ", i - 1)
            else
                print("Load test script successful, SM receive msg: ", resp," from Sequencer ", i - 1)
            end
        end
    end

    return isLoaded;
end

local function tableMerge( tab1, tab2 )
    for k,v in pairs(tab2) do
        if type(v) == "table" then
            tableMerge(tab1[k], v)
        else
            tab1[k] = v
        end
    end
end

function server:SendStartToSeq()
    
    local isFix = sm:state_switch(fixtureSM.EVENT.START)
    if not isFix then
        return false;
    end
    self.testingFlag = true

    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then

            local params = nil
            -- if uut.uutSN ~= "" and uut.socketSN ~= "" then
                params = { { attributes = {MLBSN = uut.uutSN,SocketSN = uut.socketSN} } }
                local uutinfo = {}
                if (type(project.uutInfoTable) == "table" and type(project.uutInfoTable[i-1]) == "table" ) then
                    tableMerge(params[1].attributes, project.uutInfoTable[i-1])
                end
                local arr = {};
                arr[tc.MLBSN] = uut.uutSN;
                arr[tc.SocketSN] = uut.socketSN;
                tc:WriteValueArr(arr,args.module,(i-1));
            -- elseif uut.uutSN ~= "" then
            --     params = { { attributes = {MLBSN = uut.uutSN} } }
            --     tc:WriteMLBSN(uut.uutSN,args.module,(i-1));
            -- elseif uut.socketSN ~= "" then
            --     params = { { attributes = {SocketSN = uut.socketSN} } }
            --     tc:WriteSocketSN(uut.uutSN,args.module,(i-1));
            -- end

            local msg = common.generateReqMsg("run", params)
            print("SM send start msg to Sequencer ", i - 1," is:", msg)
            uut.seqReq:send(msg)

        end
    end

    for i,uut in ipairs(self.uuts) do
        if uut.uutEnable then
            local resp = uut.seqReq:recv()
            print("SM receive msg from Sequencer ", i - 1," is:", resp)
            if resp == nil or string.match(tostring(resp), "error") then
                uut.flag = true
            end
        end
    end

    return true;
end


function server:HandleStartMsg(json_obj)
    if self.testingFlag then
        logger:warn("SM in Testing status")
        return false, "SM in Testing status"
    else
        if json_obj.times == nil or type(json_obj.times) ~= "number"  then
            return false, "times is invalid params"
        else
            self.loopInfo.totalLoopTimes = tonumber(json_obj.times)
            if self.loopInfo.totalLoopTimes > 1 then
                sm:SetLoopTestFlag(true)
                self.stopLoopFlag = false
            end
        end

        if json_obj.uutinfo then
            for _,uut in ipairs(self.uuts) do
                uut.uutEnable = false
                uut.flag = not uut.uutEnable
            end

            if not self:HandleSetUutSNMsg(json_obj.uutinfo) then
                return false, "invalid params in uutinfo"
            end
        else
            for _,uut in ipairs(self.uuts) do
                uut.uutEnable = true
                uut.flag = not uut.uutEnable
            end
        end

        self:SendStartToSeq()
        return true
    end
end

--[[

function server:HandleUutEnableMsg(json_obj)
    for _,item in pairs(json_obj) do
        slotNum = item.uutNum
        if slotNum < 0 or slotNum >= self.uuts.n then
            logger:error("slot number %d is wrong in \"setsn\" msg", slotNum)
            
            return false
        end

        if type(item.enable) ~= "boolean" then
            logger:error("enable is not type of boolean at slot number %d", slotNum)
            return false
        end

        uut = self.uuts[slotNum + 1]

        uut.uutEnable = item.enable
        uut.flag = not uut.uutEnable
    end

    for i,v in ipairs(self.uuts) do
        print(v.uutNum, v.uutSN, v.uutEnable, v.flag)
    end

    return true

end

--]]




function server:TriggerRepHandler(json_obj)
    local isRep = project.TriggerRepHandler(json_obj, self.triggerRep, self.uuts);

    -- if json_obj["method"] == "setsn" then
    --     if self:HandleSetUutSNMsg(json_obj["kwargs"]) then
    --         self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
    --     else
    --         self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21001, "invalid params of request"))
    --     end

    if json_obj["method"] == "load" then
        self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"],
                                                        self:SendLoadToSeq(tostring(json_obj["kwargs"]["file"]))))

    elseif json_obj["method"]=="start" then
        self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
        local result, err_msg = self:HandleStartMsg(json_obj["kwargs"])

        -- if result then
        --     self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
        -- else
        --     self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21002, err_msg))
        -- end

    elseif json_obj["method"] == "abort" then
        self:SendAbortToSeq()
        self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))

    -- elseif json_obj["method"] == "uutenable" then
    --     if self:HandleUutEnableMsg(json_obj["kwargs"]) then
    --         self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
    --     else
    --         self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21003, "invalid params of request"))
    --     end

    elseif json_obj["method"] == "project_cmd" then
        local ret = project.DealWithSpecialMsg(json_obj, self.triggerRep, self.uuts);
        self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
    elseif not isRep then
        logger:warn("unknown msg type from ATManager")
        self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21005, "unknown msg type"))
    end
end

function server:RegisterTriggerRepHandler()
    self.zmqPoller:add(self.triggerRep, zmq.POLLIN, function()
        msg, more = self.triggerRep:recv()
        if msg then
            print("SM received msg from IDE is: ", msg)
            local json_obj = json.decode(msg)
            if json_obj ~= nil then
                local result, ret = pcall(self.TriggerRepHandler, self, json_obj)
                if result == false then
                    self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21004,
                                                                     "server internal error"))
                    local errMsg = string.format("Error occur in TriggerRepHandler %s : %s", json_obj["method"],
                                                 tostring(ret));
                    print(errMsg);
                    logger:error(errMsg);
                end

            else
                logger:error("decode IDE json msg failed")
                self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21007,
                                                                 "invalid msg request"))
            end
        else
            logger:error("receive msg from IDE failure; error msg: %s", tostring(more))
            self.triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -21008,
                                                             "receive msg from IDE failure"))
        end
    end)
end


-- function  server:RegisterSeqSubHandler()
--     for i,uut in ipairs(self.uuts) do
--         self.zmqPoller:add(uut.seqSub, zmq.POLLIN, function()
--               local msg = uut.seqSub:recv()

--               -- deal with SEQUENCE_END msg
--               if string.match(msg,"\"event\": 1") then  
--                   print("SM receive Sequencer ", i - 1," sub msg: ", msg)
--                   uut.flag = true

--                 result, ret = pcall(project.DealWithTestingEndMsg, json.decode(msg))
--                 if result == false then
--                     logger:error("%s", ret)
--                 end


--                   if self:CheckAllFlag() then
--                       sm:state_switch(fixtureSM.EVENT.FINISH)
--                       sm:state_switch(fixtureSM.EVENT.WILL_UNLOAD)
--                       sm:state_switch(fixtureSM.EVENT.REMOVED)

--                       self:ClearAllFlag()

--                       self.testingFlag = false
--                       self.loopInfo.currentLoopTimes = self.loopInfo.currentLoopTimes + 1
--                       print("currentLoopTimes: ",self.loopInfo.currentLoopTimes," totalLoopTimes:", self.loopInfo.totalLoopTimes)

--                       if self.loopInfo.totalLoopTimes > self.loopInfo.currentLoopTimes and not self.stopLoopFlag then
--                           ztimer.sleep(200)
--                           self:SendStartToSeq()
--                       else
--                           self:ClearAllSN()
--                           self.loopInfo.currentLoopTimes = 0
--                           print("SM testing finished and Wait for Trigger")
--                       end
--                   end

--                   -- tc:ClearContent(args.module,i-1);
--               end
--         end)    
--     end    
-- end

function  server:RegisterDataloggerSubHandler()
    for i,uut in ipairs(self.uuts) do
        self.zmqPoller:add(uut.dataloggerSub, zmq.POLLIN, function()
              local msg = uut.dataloggerSub:recv()

              if string.match(msg,"\"result\"") then  
                  print("SM receive Datalogger ", i - 1," sub msg: ", msg)
                  uut.flag = true

                result, ret = pcall(project.DealWithTestingEndMsg, json.decode(msg))
                if result == false then
                    logger:error("%s", ret)
                end


                  if self:CheckAllFlag() then
                      sm:state_switch(fixtureSM.EVENT.FINISH)
                      sm:state_switch(fixtureSM.EVENT.WILL_UNLOAD)
                      sm:state_switch(fixtureSM.EVENT.REMOVED)

                      self:ClearAllFlag()

                    self.testingFlag = false
                    self.loopInfo.currentLoopTimes = self.loopInfo.currentLoopTimes + 1
                    print("currentLoopTimes: ", self.loopInfo.currentLoopTimes, " totalLoopTimes:",
                          self.loopInfo.totalLoopTimes)

                      if self.loopInfo.totalLoopTimes > self.loopInfo.currentLoopTimes and not self.stopLoopFlag then
                          ztimer.sleep(200)
                          self:SendStartToSeq()
                      else
                          self:ClearAllSN()
                          self.loopInfo.currentLoopTimes = 0
                          print("SM testing finished and Wait for Trigger")
                      end
                  end

                  -- tc:ClearContent(args.module,i-1);
              end
        end)    
    end    
end

function server:RegisterSocketsHandler()
    -- self:RegisterSeqSubHandler()
    self:RegisterTriggerRepHandler()
    self:RegisterDataloggerSubHandler()
end


function server:New(ctx, args)
    if self.singleFlag then
        logger:fatal("Server class can have only one instance") 
        return nil, "Server class can have only one instance"
    end

    obj = {
        loopInfo = {totalLoopTimes = 1, currentLoopTimes = 0},
        testingFlag = false,
        triggerRep = nil,
        zmqPoller = nil,
        uuts = {},
        stopLoopFlag = true
    }

    setmetatable(obj, self)
    self.__index = self

    self.singleFlag = true

    for i=1, args.slots do 
        -- local uut = {flag = false, uutEnable = true, uutSN = "", socketSN = "", seqSub = nil, seqReq = nil}
        -- local addr = zmqConf.get_addr("STATEMACHINE_SUB_ADDR", "SEQUENCER_PUB", args.module, args.slots, i - 1)
        -- print("< StateMachine > Sequencer SUB addr: ", addr)

        local uut = {flag = false, uutEnable = true, uutSN = "", socketSN = "", dataloggerSub = nil, seqReq = nil}
        local addr = zmqConf.get_addr("STATEMACHINE_SUB_ADDR", "LOGGER_PUB", args.module, args.slots, i - 1)
        print("< StateMachine > DATALOGGER SUB addr: ", addr)
        sc, err = ctx:socket{zmq.SUB, connect = addr, subscribe = ""}
        zmq.assert(sc, err)
        -- uut.seqSub = sc
        uut.dataloggerSub = sc

        addr = zmqConf.get_addr("STATEMACHINE_REQ_ADDR", "SEQUENCER_PORT", args.module, args.slots, i - 1)
        print("< StateMachine > Sequencer REQ addr:", addr)
        sc, err = ctx:socket{zmq.REQ, connect = addr}
        zmq.assert(sc, err)
        uut.seqReq = sc

        table.insert(obj.uuts, uut)

        tc:GetFileHandle(args.module,(i-1));
        tc:ReadValue();
        -- df:GetFileHandle(args.module,(i-1));
    end

    obj.uuts.n = args.slots

    --StateMachine Trigger Rep, IDE, Fixture...
    local addr = zmqConf.get_addr("STATEMACHINE_REP_ADDR", "SM_PORT", args.module, 1, 0)
    print("< StateMachine > Trigger REP addr:", addr)
    obj.triggerRep, err = ctx:socket{zmq.REP, bind = addr}
    zmq.assert(obj.triggerRep, err)

    obj.zmqPoller = zpoller.new(args.slots)
    self.singleFlag = true

    return obj
end

function server:Run()
    print("SM Started successful and wait for trigger")
    self.zmqPoller:start()
end


return server


