require("pathManager");
local json = require("dkjson");
local LockerUtil = require("utils.LockerUtil")
local _DF = {};

_DF.FileData = {};
_DF.FileLock = {};
_DF.FilePath = {};
_DF.Slot = nil;

_DF.SkipMtcp = "SkipMtcp";
_DF.UseMtcp  = "UseMtcp";

_DF.Flags = {
	SkipMtcp = false,
	UseMtcp  = false,
};

_DF.ConfigFolder = "C:\\vault\\Intelli_Config"
-- MakeNFolder(_DF.ConfigFolder);

function _DF:ReadFile(Module,Slot)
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

function _DF:GetFileHandle(module,slot)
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

	local Path = JoinPath(_DF.ConfigFolder, "DF_Module")..tostring(module).."_SLot"..tostring(slot)..".df";
	local locker = LockerUtil:new("DF_Module"..tostring(module).."_SLot"..tostring(slot))
	if locker == nil then
		error("create Locker ByPath fail:"..Path);
	end
	self.FilePath[module][slot] = Path;
	self.FileLock[module][slot] = locker;

	-- local fp = io.open(Path,"r");
	-- if fp == nil then
		local fp = io.open(Path,"w+");
		fp:write(tostring(json.encode(self.Flags)));
		fp:flush();
		fp:close();
	-- else
	-- 	fp:close();
	-- end

	return self.FileLock[module][slot];
end

function _DF:CloseFileHandle()
	-- body
	for k,v in pairs(self.FileLock) do
		for m,n in pairs(v) do
			n:delete();
		end
	end
end

function _DF:GetFlag(key,Module,Slot)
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

function _DF:GetSkipMtcpFlag(Module,Slot)
	return _DF:GetFlag(self.SkipMtcp,Module,Slot);
end

function _DF:GetUseMtcpFlag(Module,Slot)
	return _DF:GetFlag(self.UseMtcp,Module,Slot);
end

return _DF;