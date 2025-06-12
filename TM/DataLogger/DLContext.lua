
local DLCommon = require("DLCommon")
local _DLContext = {};
local tc = require("TestContext.TestContext");
_DLContext.ScriptName   = ""
_DLContext.ScriptVersion   = ""
_DLContext.ScriptPath   = ""
_DLContext.StartTime  = ""
_DLContext.StopTime   = ""
_DLContext.TotalTime  = ""
_DLContext.MLBSN      = ""
_DLContext.SocketSN   = ""
_DLContext.TestResult = ""
_DLContext.ErrorMsg   = ""
_DLContext.FailItems  = ""
_DLContext.ItemsErrMsg= ""
_DLContext.isPubResult= false
_DLContext.ItemsFailList = {}

_DLContext.PivotLogFullPath = "";

function _DLContext:ClearContext()
	-- body
	self.StartTime  = ""
	self.StopTime   = ""
	self.TotalTime  = ""
	self.TestDate   = ""
	self.MLBSN      = ""
	self.SocketSN   = ""
	self.TestResult = ""
	self.ItemsErrMsg= ""
	self.ItemsFailList = nil;
	self.ItemsFailList = {};
	self.isPubResult = false;
end

function _DLContext:ResolveMessage(MsgTime,MsgContent)
	if MsgContent.event == DLCommon.MsgType.MSG_FILE_HEAD then
		local CsvFile = tostring(MsgContent.file);
		self.ScriptPath,self.ScriptName = string.match(CsvFile,"(.+)/(.+)%.csv"); 
		if self.ScriptPath == nil then
			self.ScriptPath,self.ScriptName = string.match(CsvFile,"(.+)\\(.+)%.csv");
		end
		if self.ScriptName ~= nil then 
			self.ScriptVersion = string.match(self.ScriptName, ".*%_%_(.+)") 
		end
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_ATIRIBUTE_FOUND then
		if MsgContent.data.name == "MLBSN" then
        	self.MLBSN = MsgContent.data.value;
        elseif MsgContent.data.name == "SocketSN" then
        	self.SocketSN = MsgContent.data.value;
		end
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_START then
		self:ClearContext();
		self.StartTime = os.date("%Y").."-"..tostring(MsgTime);
		self.TestDate  = string.match(self.StartTime,"(.+)_");
		tc:ReadValue();
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_END then
		self.StopTime = os.date("%Y").."-"..tostring(MsgTime);
		self.TotalTime = DLCommon:getDeltaTime(self.StartTime,self.StopTime);
		if MsgContent.data.result == 1 then
			self.TestResult = "PASS";
		else
			self.TestResult = "FAIL"
		end
		return;
	elseif MsgContent.event == DLCommon.MsgType.MSG_ITEM_END then
		if MsgContent.data.result == -1 then
			self.ItemsErrMsg = string.gsub(MsgContent.data.error,",",";");
			self.ItemsErrMsg = string.gsub(self.ItemsErrMsg,"\r","\t");
			self.ItemsErrMsg = string.gsub(self.ItemsErrMsg,"\n","\t");
			self.ItemsFailList[#self.ItemsFailList+1] =  MsgContent.data.tid;
		elseif MsgContent.data.result == false then
			self.ItemsFailList[#self.ItemsFailList+1] =  MsgContent.data.tid;
		end
	end
end

return _DLContext;