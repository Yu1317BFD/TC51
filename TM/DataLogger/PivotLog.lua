
local DLCommon = require("DLCommon")
local DLContext = require("DLContext")
local _PivotLog = {};
local path = require("pl.path")
local log = require("utils.LogFile");

_PivotLog.Path = JoinPath(DLCommon.logBaseFolder,"Pivot_Log_Module"..tostring(args.module).."_Slot"..tostring(args.uut));
_PivotLog.Name = "";
_PivotLog.Content = {};
_PivotLog.Item = {0};


if not path.isdir(_PivotLog.Path) then
	MakeNFolder(_PivotLog.Path);
	print("mkdir ".._PivotLog.Path.."successful")
end

function _PivotLog:SavePivotLog(content)

	local path_log = JoinPath(JoinPath(self.Path,os.date("%Y-%m-%d")),tostring(DLContext.MLBSN));
	if not path.isdir(path_log) then
		MakeNFolder(path_log);
		print("mkdir "..path_log.."successful")
	end
	DLContext.PivotLogFullPath = JoinPath(tostring(path_log),self.Name..".csv");
	print("DLContext.PivotLogFullPath :",DLContext.PivotLogFullPath);

	log.SetMode(self.Name,"w+");
	if log.open(path_log, self.Name, "csv") then
		log.write(self.Name,content,false);
		log.close(self.Name);
		print("write povit csv successful\n");
	else
		print("can not write file:"..DLContext.PivotLogFullPath);
		print("error msg is:"..tostring(msg));
	end
end

function _PivotLog:ResolveMessage(MsgTime,MsgContent)
	if MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_START then
		self.Item = nil;
		self.Item = {};
		self.Content = nil;
		self.Content = {};

		self.Item[1] = 0;  --Item index
		self.Content[1] = "index,group,groupinfo,item,starttime,endtime,testtime,low,high,unit,value,result";
		self.Name = "Module"..tostring(args.module).."_Slot"..tostring(args.uut).."_MLBSN_".."SOCKETSN".."_"..os.date("%Y-")..tostring(string.gsub(tostring(MsgTime),"[:%.]+","-")).."_pivot";
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_ITEM_START then
		self.Item[1] = self.Item[1] + 1;
		self.Item[2] = tostring(MsgContent.data.group)
		self.Item[3] = tostring(MsgContent.data.description)
		self.Item[4] = tostring(MsgContent.data.tid)
		self.Item[5] = tostring(MsgTime)
		self.Item[6] = tostring(MsgTime)
		self.Item[7] = ""
		self.Item[8] = tostring(MsgContent.data.low)
		self.Item[9] = tostring(MsgContent.data.high)
		self.Item[10] = tostring(MsgContent.data.unit)
		self.Item[11] = ""
		self.Item[12] = ""
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_ITEM_END then

		self.Item[6] = tostring(MsgTime)

		local st = os.date("%Y-")..self.Item[5];
		local et = os.date("%Y-")..self.Item[6];
		local x = DLCommon:getDeltaTime(st,et);
		self.Item[7] = tostring(x);
		self.Item[11] = string.gsub(tostring(MsgContent.data.value),",",";");
		if MsgContent.data.result == true or MsgContent.data.result == 1 then
			self.Item[12] = "PASS";
		else
			self.Item[12] = "FAIL";
		end
		self.Content[#self.Content+1] = table.concat(self.Item, ",");
		return;

	elseif MsgContent.event == DLCommon.MsgType.MSG_SEQUENCE_END then
		self.Name = string.gsub(self.Name,"MLBSN",tostring(DLContext.MLBSN));
		self.Name = string.gsub(self.Name,"SOCKETSN",tostring(DLContext.SocketSN));
		self.Name = DLCommon:ParseFileOrFolderName(self.Name);

		self:SavePivotLog(table.concat(self.Content, "\n"));
		return;

	end
end

return _PivotLog;