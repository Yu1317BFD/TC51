require("pathManager");
local json = require("dkjson");
local LockerUtil = require("utils.LockerUtil")
local _TC = {};
local TConfig = require("TestContext.TestConfig");
_TC.FileData = {};
_TC.FileLock = {};
_TC.FilePath = {};
_TC.Module = nil;
_TC.Slot = nil;

_TC.MLBSN     = "MLBSN";
_TC.SocketSN  = "SocketSN";
_TC.LogFolder = "LogFolder";
_TC.StartTime = "StartTime";
_TC.StopTime  = "StopTime";
_TC.TotalTime = "TotalTime";

_TC.ProcessFolder = "ProcessFolder";
_TC.StationName   = "StationName";
_TC.StationStage  = "StationStage";

_TC.UUTInfo = "UUTInfo";
_TC.FixtureId = "";

function _TC:ReadFile(Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;
	local fp = io.open(self.FilePath[_module][slot],"r");
	if fp == nil then
		-- print("< readFile > : read file fail");
		return nil;
	end
	local Data = fp:read("*all");
	fp:close();

	return Data;
end

function _TC:WriteFile(Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;
	local fp = io.open(self.FilePath[_module][slot],"w+");
	if fp == nil then
		-- print("< readFile > : read file fail");
		return nil;
	end
	fp:write(tostring(json.encode(self.FileData[_module][slot])));
	fp:flush();
	fp:close();

	return true;
end

function _TC:GetFileHandle(module,slot)
	-- body
	if self.FileLock[module] == nil then
		self.FileLock[module] = {};
	end

	if self.FilePath[module] == nil then
		self.FilePath[module] = {};
	end

	if self.FileData[module] == nil then
		self.FileData[module] = {};
	end

	if self.FileData[module][slot] == nil then
		self.FileData[module][slot] = {};
	end

	if not self.Module then
		self.Module = module;
	end

	if not self.Slot then
		self.Slot = slot;
	end

	local Path = JoinPath(TConfig.ConfigPath, "TC_Module")..tostring(module).."_SLot"..tostring(slot)..".tc";
	local locker = LockerUtil:new("TC_Module"..tostring(module).."_SLot"..tostring(slot))
	if locker == nil then
		error("create Locker ByPath fail:"..Path);
	end
	self.FilePath[module][slot] = Path;
	self.FileLock[module][slot] = locker; 

	local fp = io.open(Path,"r");
	if fp == nil then
		fp = io.open(Path,"w+");
		fp:close();
	else
		fp:close();
	end

	return self.FileLock[module][slot];
end

function _TC:CloseFileHandle()
	-- body
	for k,v in pairs(self.FileLock) do
		for m,n in pairs(v) do
			n:delete();
		end
	end
end

function _TC:GetValue(key,Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;

	if self.FileLock[_module] == nil or self.FileLock[_module][slot] == nil then
		self:GetFileHandle(_module,slot);
	end

	if type(key) == "table" then
		local RetArr = {};
		for k,v in pairs(keyArr) do
			RetArr[v] = self.FileData[_module][slot][v]
		end
		return RetArr;
	else
		return self.FileData[_module][slot][tostring(key)];
	end
end

function _TC:GetSocketValue()
	return _TC.SocketSN;
end

function _TC:ReadValue(key,Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;

	if self.FileLock[_module] == nil or self.FileLock[_module][slot] == nil then
		self:GetFileHandle(_module,slot);
	end
	self.FileLock[_module][slot]:lock();

	local tc = string.match(tostring(self:ReadFile(_module,slot)),"%{.+%}");
	self.FileData[_module][slot] = json.decode(tostring(tc));
	if self.FileData[_module][slot] == nil or type(self.FileData[_module][slot]) ~= "table" then
		self.FileData[_module][slot] = {};
	end
	self.FileLock[_module][slot]:unlock();

	if type(key) == "table" then
		local RetArr = {};
		for k,v in pairs(keyArr) do
			RetArr[v] = self.FileData[_module][slot][v]
		end
		return RetArr;
	else
		return self.FileData[_module][slot][tostring(key)];
	end
end

function _TC:WriteValue(key,value,Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;
	
	if self.FileLock[_module] == nil or self.FileLock[_module][slot] == nil then
		self:GetFileHandle(_module,slot);
	end
	self.FileLock[_module][slot]:lock();

	local tc = string.match(tostring(self:ReadFile(_module,slot)),"%{.+%}");
	self.FileData[_module][slot] = json.decode(tostring(tc));
	if self.FileData[_module][slot] == nil or type(self.FileData[_module][slot]) ~= "table" then
		self.FileData[_module][slot] = {};
	end

    self.FileData[_module][slot][key] = value;
    self:WriteFile(_module, slot);
    self.FileLock[_module][slot]:unlock();
end

function _TC:WriteUUTInfoValue(key, value, Module, Slot)
    -- body
    local slot = Slot or self.Slot;
    local _module = Module or self.Module;

    if self.FileLock[_module] == nil or self.FileLock[_module][slot] == nil then
        self:GetFileHandle(_module, slot);
    end
    self.FileLock[_module][slot]:lock();

    local tc = string.match(tostring(self:ReadFile(_module, slot)), "%{.+%}");
    self.FileData[_module][slot] = json.decode(tostring(tc));
    if self.FileData[_module][slot] == nil or type(self.FileData[_module][slot]) ~= "table" then
        self.FileData[_module][slot] = {};
    end

    self.FileData[_module][slot]["UUTInfo"][key] = value;
    self:WriteFile(_module, slot);
    self.FileLock[_module][slot]:unlock();
end

function _TC:WriteValueArr(DataArr,Module,Slot)
	-- body
	local slot = Slot or self.Slot;
	local _module = Module or self.Module;

	if self.FileLock[_module] == nil or self.FileLock[_module][slot] == nil then
		self:GetFileHandle(_module,slot);
	end
	self.FileLock[_module][slot]:lock();

	local tc = string.match(tostring(self:ReadFile(_module,slot)),"%{.+%}");
	self.FileData[_module][slot] = json.decode(tostring(tc));
	if self.FileData[_module][slot] == nil or type(self.FileData[_module][slot]) ~= "table" then
		self.FileData[_module][slot] = {};
	end

	for k,v in pairs(DataArr) do
		self.FileData[_module][slot][k] = v;
	end
	self:WriteFile(_module,slot);
	self.FileLock[_module][slot]:unlock();
end

function _TC:ClearContent(Module, Slot)
    -- body
    local slot = Slot or self.Slot;
    local _module = Module or self.Module;
    assert(self.FileLock[_module][slot],
           "Module" .. tostring(_module) .. " Slot" .. tostring(slot) .. " Test Context Handle is nil"):seek("set");
    self.FileData[_module][slot] = nil;
    self.FileData[_module][slot] = {};
    self.FileLock[_module][slot]:lock();
    self:WriteFile(_module, slot);
    self.FileLock[_module][slot]:unlock();
end

function _TC:WriteMLBSN(value,Module,Slot)
	-- body
	return self:WriteValue(self.MLBSN,value,Module,Slot);
end

function _TC:ReadMLBSN(Module,Slot)
	-- body
	return self:ReadValue(self.MLBSN,Module,Slot);
end

function _TC:GetMLBSN(Module,Slot)
	-- body
	return self:GetValue(self.MLBSN,Module,Slot);
end

function _TC:WriteSocketSN(value,Module,Slot)
	-- body
	return self:WriteValue(self.SocketSN,value,Module,Slot);
end

function _TC:ReadSocketSN(Module,Slot)
	-- body
	return self:ReadValue(self.SocketSN,Module,Slot);
end

function _TC:GetSocketSN(Module,Slot)
	-- body
	return self:GetValue(self.SocketSN,Module,Slot);
end

function _TC:WriteProcessPath(value,Module,Slot)
	-- body
	return self:WriteValue(self.ProcessFolder,value,Module,Slot);
end

function _TC:ReadProcessPath(Module,Slot)
	-- body
	return self:ReadValue(self.ProcessFolder,Module,Slot);
end

function _TC:GetProcessPath(Module,Slot)
	-- body
	return self:GetValue(self.ProcessFolder,Module,Slot);
end

function _TC:WriteStationName(value,Module,Slot)
	-- body
	return self:WriteValue(self.StationName,value,Module,Slot);
end

function _TC:ReadStationName(Module,Slot)
	-- body
	return self:ReadValue(self.StationName,Module,Slot);
end

function _TC:GetStationName(Module,Slot)
	-- body
	return self:GetValue(self.StationName,Module,Slot);
end

function _TC:WriteStationStage(value,Module,Slot)
	-- body
	return self:WriteValue(self.StationStage,value,Module,Slot);
end

function _TC:ReadStationStage(Module,Slot)
	-- body
	return self:ReadValue(self.StationStage,Module,Slot);
end

function _TC:GetStationStage(Module,Slot)
	-- body
	return self:GetValue(self.StationStage,Module,Slot);
end

function _TC:WriteUUTInfo(value,Module,Slot)
	-- body
	return self:WriteValue(self.UUTInfo,value,Module,Slot);
end

function _TC:ReadUUTInfo(Module,Slot)
	-- body
	return self:ReadValue(self.UUTInfo,Module,Slot);
end

function _TC:GetUUTInfo(Module,Slot)
	-- body
	return self:GetValue(self.UUTInfo,Module,Slot);
end

return _TC;