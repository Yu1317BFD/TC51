local json = require("dkjson")
local common = require("SMCommon")
-- local MtcpClient = require("MtcpReqClient")
local tc = require("TestContext.TestContext");
-- local df = require("TestContext.DebugFlag");
-- local loadLimit = require("loadLimit");
local time_utils = require("utils.time_utils")
local tmPlugin = require("TestContext.TMPlugin");
local project = {}
-- local TestScriptList = {
-- 	PROX = "CYG8233__PROX_TEST",
-- 	MRR = "CYG8233__MRR_TEST",
-- 	LIV = "CYG8233__LIV_TEST",
-- 	DA = "CYG8233__DA_TEST",
-- };

-- local LotFileList = {
-- 	newlot = "LOT_START_pivotReport",
-- 	endlot = "LOT_END_pivotReport",
-- };

local function SendLoadToSeq(uut,path,slot)
	local isLoaded = true;
	if uut.uutEnable then
		local msg = common.generateReqMsg("load",{path})
		print("Project.lua->>SM send load msg: ", msg," to Sequencer ",slot)
		uut.seqReq:send(msg)

		local resp = uut.seqReq:recv()
		if not string.find(tostring(resp),"has been loaded") then
			isLoaded = false;
			print("Project.lua->>Load test script fail, SM receive msg: ",resp," from Sequencer ", slot)
		else
			print("Project.lua->>Load test script successful, SM receive msg: ",resp," from Sequencer ", slot)
		end
	end

	return isLoaded;
end

local function SendStepToSeq(uut,slot)
	local isPass = true;
	if uut.uutEnable then
		local msg = common.generateReqMsg("step")
		print("Project.lua->>SM send step msg: ", msg," to Sequencer ",slot)
		uut.seqReq:send(msg)

		local resp = uut.seqReq:recv()
		if string.find(tostring(resp),"error") then
			isPass = false;
			print("Project.lua->>step test script fail, SM receive msg: ", resp," from Sequencer ", slot)
		else
			print("Project.lua->>step test script successful, SM receive msg: ", resp," from Sequencer %d ", slot)
		end
	end

	return isPass;
end

local function FixtureReset(times)
	-- body
	local Count = (times and tonumber(times)) or 1;
	local parseRet = {errorCode = -777 ,errorMsg = "unknow reset error"};
	
	for i=1,Count do
		local ret = sm.fixtureObj:release();
		if ret and json.decode(ret) then
			parseRet = json.decode(ret);
			if parseRet.errorCode >= 0 then
				-- time_utils.delay(10);
				ret = sm.fixtureObj:open();
				if ret and json.decode(ret) then
					parseRet = json.decode(ret);
					if parseRet.errorCode >= 0 then
						sm.fixtureObj:remove();
						return true,{errorCode = 100, errorMsg = "Fixture reset successful"};
					end
				end
			end
		end

		time_utils.delay(50);
	end
	
	return false,parseRet;
end

local mtcpCsvName = "TM__Test";
local sequencePath = JoinPath(CurrentDir(), "profile")

-- 在这里添加各个项目自己特殊化的初始化逻辑
-- 如果初始化失败可以退出整个程序
-- ctx：创建成功的ZMQ content
function project.Init(ctx)
    -- MtcpClient:InitClient();
    -- if args.motion and args.motion > 0 then
    -- 	local _isResetOK,resetInfo = FixtureReset(args.motion);
    -- 	if _isResetOK then
    -- 		sm.fixtureObj.isResetOK = true;
    -- 		print("fixture reset successful while start TM");
    -- 	else
    -- 		sm.fixtureObj.isResetOK = false;
    -- 		print("fixture reset fail while start TM",resetInfo.errorMsg);
    -- 	end
    -- end
end


-- 在这里添加各个项目跟IDE定制化协议处理流程, 
-- 在该函数里面不能调用os.exit类似退出整个程序的代码

-- json_obj:json对象
-- triggerRep: ZMQ RESP for IDE;用来回复json格式的消息给IDE，必须有回复,
--             调用方法eg：triggerRep:send(json.encode({["status"] = "OK"}))

function project.DealWithSpecialMsg(json_obj, triggerRep, uuts)	
	-- triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], -999, "SM do not deal the '"..tostring(json_obj["kwargs"] and json_obj["kwargs"]["key"]).."'"))
	-- if json_obj["cmd"] == "reset" then
	-- 	-- local slotNum = json_obj["uutNum"] and tonumber(json_obj["uutNum"]);
	-- 	-- if slotNum == nil or slotNum < 0 or slotNum >= uuts.n then
	-- 	-- 	logger:error("project.DealWithSpecialMsg : slot number %d is wrong in \"PROJECT_CMD\" msg", slotNum)
	-- 	-- 	return false;
	-- 	-- end

	-- 	-- local ResetTestScript = JoinPath(CurrentDir(), "profile/Fixture__Reset.csv")
	-- 	-- if SendLoadToSeq(uuts[slotNum+1],ResetTestScript,slotNum) then
	-- 	-- 	for i=1,4 do
	-- 	-- 		SendStepToSeq(uuts[slotNum+1],slotNum);
	-- 	-- 		time_utils.delay(5);
	-- 	-- 	end
	-- 	-- end

	-- 	-- SendLoadToSeq(uuts[slotNum+1],args.profile,slotNum)

	-- 	triggerRep:send(common.generateSuccRespMsg(json_obj["cmd"], json_obj["id"], true))
	-- 	local _isResetOK,resetInfo = FixtureReset(args.motion);
	-- 	sm:PubState("SM_RESET",resetInfo.errorCode,resetInfo.errorMsg);

	-- 	-- if _isResetOK then
	-- 	-- 	triggerRep:send(common.generateSuccRespMsg(json_obj["cmd"], json_obj["id"], true, resetInfo))
	-- 	-- else
	-- 	-- 	triggerRep:send(common.generateErrorRespMsg(json_obj["cmd"], json_obj["id"], resetInfo.errorCode, resetInfo.errorMsg))
	-- 	-- end
	-- elseif json_obj["cmd"] == "isReset" then

	-- 	if sm.fixtureObj.isResetOK then
	-- 		triggerRep:send(common.generateSuccRespMsg(json_obj["cmd"], json_obj["id"], true))
	-- 	else
	-- 		triggerRep:send(common.generateErrorRespMsg(json_obj["cmd"], json_obj["id"], -200 , "Fixture Init Reset Fail"))
	-- 	end
	-- else
	-- 	triggerRep:send(common.generateSuccRespMsg(json_obj["cmd"], json_obj["id"], true))
	-- end

end

project.uutInfoTable = {};
for i=1,args.slots do
	project.uutInfoTable[i-1] = {}; 
end

--{"kwargs":{"uutinfo":[{"SN":"","SocketSN":"","uutNum":0,"Enable":true}],"times":1},"method":"start","id":"jkykqig94sstpr3q8nho4wmy5x52thon","jsonrpc":"2.0"}

function project.TriggerRepHandler(json_obj, triggerRep, uuts)
	
	if json_obj["method"] == "uutinfo" and json_obj["kwargs"] then
		for _,item in pairs(json_obj["kwargs"].uutinfo) do
			local slotNum = tonumber(item.uutNum)
			if slotNum < 0 or slotNum >= uuts.n then
				error(string.format("project.TriggerRepHandler : slot number %d is wrong in \"setsn\" msg", slotNum));
			end

			print("TriggerRepHandler uutinfo for slot",slotNum)
			for k,v in pairs(item) do
				print(k,v)
				if k ~= "SN" and k ~= "SocketSN" then
					project.uutInfoTable[slotNum][k] = v;
				end
			end
			-- project.uutInfoTable[slotNum]["Temp"] = item.Temp;
			-- project.uutInfoTable[slotNum]["isUpload"] = item.isUpload;
			local vauleTable = {
				[tc.MLBSN] = item.SN,
				[tc.SocketSN] = item.SocketSN,
				[tc.UUTInfo] = project.uutInfoTable[slotNum]
			};
			tc:WriteValueArr(vauleTable,args.module,slotNum);

			-- tc:WriteUUTInfo(project.uutInfoTable[slotNum],args.module,slotNum);
			-- tc:WriteMLBSN(item.SN,args.module,slotNum);
			-- tc:WriteSocketSN(item.SocketSN,args.module,slotNum);
		end

		triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
		return true;
	elseif json_obj["method"] == "start" and json_obj["kwargs"] then

		-- self.triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true));

		for _,item in pairs(json_obj["kwargs"].uutinfo) do
			local slotNum = tonumber(item.uutNum)
			if slotNum < 0 or slotNum >= uuts.n then
				error(string.format("project.TriggerRepHandler : slot number %d is wrong in \"setsn\" msg", slotNum));
			end

			tmPlugin.slot = slotNum;
			--if (project.uutInfoTable[slotNum].isUpload == true and not df:GetSkipMtcpFlag(args.module,slotNum)) or df:GetUseMtcpFlag(args.module,slotNum) then
			if	project.uutInfoTable[slotNum].isUpload == true then
				local stationName = tostring(tc:GetStationName());
				--local stationStage = tc:GetStationStage();
				-- if string.find(stationName,"PROX") then
				-- 	MtcpClient.Port = 61822;
				-- elseif string.find(stationName,"LIV") then
				-- 	MtcpClient.Port = 61824;
				-- elseif string.find(stationName,"MRR") then
				-- 	MtcpClient.Port = 61828;
				-- elseif string.find(stationName,"DA") then
				-- 	MtcpClient.Port = 61826;
				-- end

				-- local flag,ret1,ret2 = MtcpClient:SendRequest2Mtcp(args.module,slotNum);
				-- if flag then
				-- 	local path = ret1;
				-- 	if TestScriptList[stationName] == nil then
				-- 		tmPlugin.ShowMsgBox(0,"invalid stationName :"..tostring(stationName),"Request MTCP Fail");
				-- 		error(string.format("project.TriggerRepHandler : invalid stationName :%s", stationName));
				-- 	end

				-- 	local sequenceCsv = JoinPath(sequencePath, TestScriptList[stationName])..".csv"
				-- 	local newTestScript = JoinPath(sequencePath, "mtcpCsv_"..TestScriptList[stationName])..".csv"
				-- 	if loadLimit.loadLimit(path,sequenceCsv,newTestScript) then
				-- 		SendLoadToSeq(uuts[slotNum+1],string.gsub(newTestScript,"\\","/"),slotNum);
				-- 	else
				-- 		tmPlugin.ShowMsgBox(0,"load limit to script fail :"..tostring(path),"Request MTCP Fail");
				-- 		error(string.format("project.TriggerRepHandler : load limit to script fail :%s", path));
				-- 	end
				-- else
				-- 	local errCode = ret1;
				-- 	local errMsg = ret2;
				-- 	tmPlugin.ShowMsgBox(errCode,errMsg,"Request MTCP Fail");
				-- 	error(string.format("project.TriggerRepHandler : request test script from MTCP fail"));
				-- end
			end
		end
        -- elseif json_obj["method"] == "newlot" or json_obj["method"] == "endlot" then
        -- 	local lotFile = JoinPath(JoinPath(sequencePath,"LOT"), LotFileList[json_obj["method"]])..".csv"
        -- 	local flag,ret1,ret2 = MtcpClient:SendLotInfo2Mtcp(lotFile);
        -- 	if flag then
        -- 		triggerRep:send(common.generateSuccRespMsg(json_obj["method"], json_obj["id"], true))
        -- 	else
        -- 		local errCode = ret1;
        -- 		local errMsg = ret2;
        -- 		triggerRep:send(common.generateErrorRespMsg(json_obj["method"], json_obj["id"], errCode, errMsg))
        -- 	end
        -- 	return true
	end
	
	return false;
end

-- 测试完成，Sequence public test end 消息；SM会处理该消息
-- 各个项目可以在此添加特殊化处理流程
-- 在该函数里面不能调用os.exit类似退出整个程序的代码

-- json_obj:json对象

function project.DealWithTestingEndMsg(json_obj)
	-- body
end

return project
