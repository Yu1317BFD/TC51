
local DLCommon = require("DLCommon")
local DLContext = require("DLContext")
local LogPub = require("LoggerPub")
local json = require("dkjson")
-- local tc   = require("TestContext.TestContext")
local TConfig = require("TestContext.TestConfig");
local _StatisticsLog = {};

require("pathManager")
local testconfigpath = deleteLastPathComponent(CurrentDir()).."\\TM\\TesterConfig\\TesterMsgConfig.json"
print(testconfigpath)
local loginuserinfopath = "C:\\vault\\LoginUserInfo.json"
print(loginuserinfopath)

_StatisticsLog.Name = "TestManager_Profile_Module"..tostring(args.module).."_Slot"..tostring(args.uut).."_DefaultName";
_StatisticsLog.FullPath = JoinPath(DLCommon.logBaseFolder,"Module"..tostring(args.module).."_Slot"..tostring(args.uut).."_TestScript.csv");
_StatisticsLog.FullPath_o = JoinPath(DLCommon.logBaseFolder,"Module"..tostring(args.module).."_Slot"..tostring(args.uut).."_TestScript.csv");

_StatisticsLog.ItemsName     = {};
_StatisticsLog.ItemsUpper    = {};
_StatisticsLog.ItemsLower    = {};
_StatisticsLog.ItemsUnit     = {};
_StatisticsLog.ItemsValue    = {};

-- _StatisticsLog.ItemsErrMsg   = "";
-- _StatisticsLog.ItemsFailList = {};

local function getValfromJson(param)
    local file = io.open(testconfigpath,"r")
    local content = file:read("*a")
    local testconfig = json.decode(content)
    file:close()
    print(testconfig[tostring(param)])
    return testconfig[tostring(param)]
end

local function getOperator()
    local file, err = io.open(loginuserinfopath,"r")
    if not file then
        print("error, open fail:", err)
        return "Unknown"
    end
    local content = file:read("*a")
    -- local testconfig = json.decode(content)
    file:close()
    local success, testconfig = pcall(json.decode, content)
    if not success then
        print("erroe,JSON fail:", testconfig)
        return "Unknown"
    end
    print(testconfig["Authority"])
    print(testconfig["ID"])
    if testconfig["ID"] and testconfig["ID"] ~= "" then
        return testconfig["ID"]
    else
        return testconfig["Authority"]
    end
    -- return loginuserinfopath["HWVersion"]
end

local function getOperatorAuthority()
    local file = io.open(loginuserinfopath,"r")
    local content = file:read("*a")
    local testconfig = json.decode(content)
    file:close()
    print(testconfig["Authority"])
    if testconfig["Authority"] == "OPERATOR" then
    	return 1
    elseif testconfig["Authority"] == "TECHNICIAN" then
    	return 2
    elseif testconfig["Authority"] == "ENGINEER" then
    	return 3
    elseif testconfig["Authority"] == "ADMINISTRATOR" then
    	return 4
    else
    	return "N/A"
    end
end

function _StatisticsLog:isLogExisted(dateTime)
	self.FullPath = JoinPath(DLCommon.logBaseFolder,self.Name.."_"..dateTime..".csv");
	self.FullPath_o = JoinPath(JoinPath(DLCommon.logBaseFolder,os.date("%Y-%m-%d")),self.Name.."_"..dateTime..".csv");

	print("self.FullPath ",self.FullPath);
	local fileFlag = io.open(self.FullPath, "r");
	if	fileFlag then
		fileFlag:close();
		return true;
	else
		return false;
	end
end

local function get_mac_windows()
    local handle = io.popen('getmac /FO CSV /NH')
    if handle then
        local result = handle:read("*a")
        handle:close()
        -- Extract the first MAC address
        local mac = result:match('"(.-)"')

        local file = io.open(testconfigpath,"r")
	    local content = file:read("*a")
	    local testconfig = json.decode(content)
	    file:close()
	    testconfig["PC_MAC"] = mac
	    print(testconfig["PC_MAC"])
	    local newContent = json.encode(testconfig)
	    print(newContent)
	    local file = io.open(testconfigpath,"w")
	    file:write(newContent)
	    file:close()
        return mac
    end
    return nil
end

function _StatisticsLog:WriteLogContent(filepath,content)
	--Appended the content at the end of the file	
	local csvFile,msg= io.open(filepath, "a");
	if csvFile then
		assert(csvFile);
		csvFile:write(content);
		csvFile:flush();
		csvFile:close();
	else
		print("can not write file:"..filepath);
		print("error msg is:"..tostring(msg))
	end

	-- collectgarbage("collect")
end

function _StatisticsLog:CombineCSVHead()
	-- body
	-- local csv_header_1 = ""..",".."KAVAN"..",".."SoftWare Version: "..""..","..""..",".."V1.0_20251017_M0".."\n";		--first Line
	-- local csv_header_2 = "SerialNumber,Config,Station ID,Site ID,Test PASS/FAIL STATUS,Error Message,List of Failing Tests,Test Start Time,Test Stop Time,Total Test Time"..","..table.concat(self.ItemsName,",").."\n";
	-- local csv_header_3 = "Upper Limit ----->,,,,,,,,,,"..table.concat(self.ItemsUpper,",").."\n";
	-- local csv_header_4 = "Lower Limit ----->,,,,,,,,,,"..table.concat(self.ItemsLower,",").."\n";
	-- local csv_header_5 = "Measurement Unit ----->,,,,,,,,,,"..table.concat(self.ItemsUnit,",").."\n";

	-- local head = csv_header_1..csv_header_2..csv_header_3..csv_header_4..csv_header_5;

	-- local csv_header_1 = ""..",".."KAVAN"..",".."SoftWare Version: "..""..","..""..",".."V1.0_20251017_M0".."\n";
	local csv_header_2 = "Barcode,ProductBthMac,ProductNo,MachineNo,FixtureNo,Cave,PC_IP,PC_Mac,SWVersion,HWVersion,Operator,OperatorAuthority,FailItem,Testresult,Test Start Time,Test Stop Time,Total Test Time"..","..table.concat(self.ItemsName,",").."\n";
	local csv_header_3 = "Upper Limit,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,"..table.concat(self.ItemsUpper,",").."\n";
	local csv_header_4 = "Lower Limit,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,"..table.concat(self.ItemsLower,",").."\n";
	local csv_header_5 = "Unit,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,N/A,"..table.concat(self.ItemsUnit,",").."\n";

	local head = csv_header_2..csv_header_3..csv_header_4..csv_header_5;

	return head;
end

function _StatisticsLog:ResolveMessage(MsgTime,MsgContent)
	if MsgContent.event == DLCommon.MsgType.MSG_FILE_HEAD then
		self.ItemsName  = nil;
		self.ItemsUpper = nil;
		self.ItemsLower = nil;
		self.ItemsUnit  = nil;
		self.ItemsName  = {};
		self.ItemsUpper = {};
		self.ItemsLower = {};
		self.ItemsUnit  = {};

		MsgContent.data = MsgContent.data:gsub("'{\\'FUNCTION\\':(.-)\\'}'", function(m1)
		    m1 = m1:gsub("\\'","'")
		    m1 = m1:gsub("\"","\\\"")
		    return "\"{'FUNCTION':"..m1.."'}\""; 
		end);
		local tableOfHeader = json.decode(MsgContent.data);
		if #self.ItemsUnit == 0 then
			for i=1,tableOfHeader[1][3] do

				tableOfHeader[i+1][2] = tableOfHeader[i+1][2]:gsub("(.+)'PARAM1':%s+\"([^\"]+)\"(.+)", function(m1,m2,m3)
				    m2 = m2:gsub("'","\"")
				    return m1.."'PARAM1': '" .. m2 .."'"..m3; 
				end);

				tableOfHeader[i+1][2] = tableOfHeader[i+1][2]:gsub("(.+)'PARAM2':%s+\"([^\"]+)\"(.+)", function(m1,m2,m3)
				    m2 = m2:gsub("'","\"")
				    return m1.."'PARAM2': '" .. m2 .."'"..m3; 
				end);

				local str2 = string.gsub(tableOfHeader[i+1][2],"\"","\\\"");
        		str2 = string.gsub(str2,"'","\"");

        		local tableInHeader = json.decode(str2);  --print(tableInHead)
        		if tableInHeader == nil then
        			error("StatisticsLog:ResolveMessage: decode tableOfHeader[i+1][2] fail: " .. tostring(str2))
        		end
        		self.ItemsName[#self.ItemsName+1] = tableInHeader.GROUP:gsub(",",";").."_"..tableInHeader.TID:gsub(",",";");
        		if tableInHeader.HIGH == "" then
        		    self.ItemsUpper[#self.ItemsUpper+1] = "N/A";
        		else
        		    self.ItemsUpper[#self.ItemsUpper+1] = tableInHeader.HIGH;
        		end
        		if tableInHeader.LOW == "" then
        		    self.ItemsLower[#self.ItemsLower+1] = "N/A";
        		else
        		    self.ItemsLower[#self.ItemsLower+1] = tableInHeader.LOW;
        		end
        		if tableInHeader.UNIT == "" then
        		    self.ItemsUnit[#self.ItemsUnit+1] = "N/A";
        		else
        		    self.ItemsUnit[#self.ItemsUnit+1] = tableInHeader.UNIT;
        		end
    		end
    	end

    	self.Name = "TestManager_Profile_Module"..tostring(args.module).."_Slot"..tostring(args.uut).."_"..tostring(DLContext.ScriptName);
    	self.Name = DLCommon:ParseFileOrFolderName(self.Name);
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_START then
		-- self.ItemsErrMsg   = "";
		-- self.ItemsFailList = nil;
		-- self.ItemsFailList = {};
		self.ItemsValue    = nil;
		self.ItemsValue    = {};
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_ITEM_START then

		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_ITEM_END then
		-- if MsgContent.data.result == -1 then
		-- 	self.ItemsErrMsg = string.gsub(MsgContent.data.error,",",";");
		-- 	self.ItemsErrMsg = string.gsub(self.ItemsErrMsg,"\r","\t");
		-- 	self.ItemsErrMsg = string.gsub(self.ItemsErrMsg,"\n","\t");
		-- 	self.ItemsFailList[#self.ItemsFailList+1] =  MsgContent.data.tid;
		-- elseif MsgContent.data.result == false then
		-- 	self.ItemsFailList[#self.ItemsFailList+1] =  MsgContent.data.tid;
		-- end

		local DataValue = MsgContent.data.value;
		if DataValue then
			DataValue = string.gsub(DataValue,",",";");
			DataValue = string.gsub(DataValue,"\r","\t");
			DataValue = string.gsub(DataValue,"\n","\t");
			self.ItemsValue[#self.ItemsValue+1] = DataValue;
		else
		    self.ItemsValue[#self.ItemsValue+1] = "This item value is nil";
		end
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_END then

		local ProductBthMac = ""
		local ProductNo = ""
		local MachineNo = ""
		local FixtureNo = ""
		local Cave = 1
		local PC_IP = ""
		local PC_Mac = ""
		local SWVersion = ""
		local HWVersion = ""
		local Operator = ""
		local OperatorAuthority = ""
		ProductBthMac =getValfromJson("ProductBthMac")
		ProductNo = getValfromJson("ProductNo")
		MachineNo = getValfromJson("MachineNo")
		FixtureNo = getValfromJson("FixtureNo")
		PC_IP = getValfromJson("PC_IP")
		-- PC_Mac = getValfromJson("PC_MAC")
		PC_Mac = get_mac_windows()

		SWVersion = getValfromJson("SWVersion")
		HWVersion = getValfromJson("HWVersion")
		-- ProductBthMac = getProductBthMac()
		-- ProductNo = getProductNo()
		-- MachineNo = getMachineNo()
		-- FixtureNo = getFixtureNo()
		-- PC_IP = getPC_IP()
		-- PC_Mac = getPC_Mac()
		-- SWVersion = getSWVersion()
		-- HWVersion = getHWVersion()
		Operator = getOperator()
		OperatorAuthority = getOperatorAuthority()

		local MLBConfig = "";
		local SNLen = #DLContext.MLBSN;
		if SNLen > 0 then
			MLBConfig = string.sub(DLContext.MLBSN,SNLen-1,SNLen-1);
		end

		local reMainCount = #self.ItemsName - #self.ItemsValue
		for i=1,reMainCount do
			self.ItemsValue[#self.ItemsValue+1] = "";
		end
		-- local CsvContent = DLContext.MLBSN..","..MLBConfig..","..TConfig.TesterName..","..tostring(args.module)..","..DLContext.TestResult..","..DLContext.ItemsErrMsg..","..table.concat(DLContext.ItemsFailList,";")..","..DLContext.StartTime..","..DLContext.StopTime..","..DLContext.TotalTime..","..table.concat(self.ItemsValue,",").."\n";		

		local CsvContent = DLContext.MLBSN..","..ProductBthMac..","..ProductNo..","..MachineNo..","..FixtureNo..","..Cave..","..PC_IP..","..PC_Mac..","..SWVersion..","..HWVersion..","..Operator..","..OperatorAuthority..","..table.concat(DLContext.ItemsFailList,";")..","..DLContext.TestResult..","..DLContext.StartTime..","..DLContext.StopTime..","..DLContext.TotalTime..","..table.concat(self.ItemsValue,",").."\n";

		-- local CsvContent = DLContext.MLBSN..","..ProductBthMac..","..ProductNo..","..MachineNo..","..FixtureNo..","..Cave..","..PC_IP..","..PC_Mac..","..SWVersion..","..HWVersion..","..Operator..","..OperatorAuthority..","..table.concat(DLContext.ItemsFailList,";")..","..DLContext.TestResult..","..DLContext.StartTime..","..DLContext.StopTime..","..DLContext.TotalTime..","..table.concat(self.ItemsValue,",").."\n";

		if self:isLogExisted(DLContext.TestDate) then			
			self:WriteLogContent(self.FullPath,CsvContent);
		else			
			local CsvHeader = self:CombineCSVHead();					
			self:WriteLogContent(self.FullPath,CsvHeader..CsvContent);			
		end	

		if not DLContext.isPubResult then	
			if MsgContent.data.result == 1 then
				LogPub:pubMsg("SequencerResult",{result=0,errStr="",pivotPath=DLContext.PivotLogFullPath},MsgTime);
			else
				LogPub:pubMsg("SequencerResult",{result=-99,errStr=table.concat(DLContext.ItemsFailList,";"),pivotPath=DLContext.PivotLogFullPath},MsgTime);
			end
		end

		collectgarbage("collect")

		return;

	end
end

return _StatisticsLog;