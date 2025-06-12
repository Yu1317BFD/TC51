-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libLockerUtil2Lua")
print("load libLockerUtil2Lua.dylib")
local LockerUtil = {}
LockerUtil.mutexList = {};
LockerUtil.mutexName = "BaseMutexName";
LockerUtil.locker = nil
LockerUtil.version = "0.0.0"

function LockerUtil:inherit()
    local clone = {}
    for k, v in pairs(self) do
        clone[k] = v
    end
    return clone
end

function LockerUtil:new(mutexName)
    if LockerUtil.mutexList[mutexName] then
        return LockerUtil.mutexList[mutexName];
    end
    
    local locker = libLockerUtil2Lua.LockerUtil()
    if locker:create(mutexName) ~= 0 then
        return nil
    end

    local clone = self:inherit()
    clone.mutexName = mutexName
    clone.locker = locker
    LockerUtil.mutexList[mutexName] = clone;
    return clone;
end

function LockerUtil:delete()
    if self.locker then
        self.locker:unlock()
        self.locker:remove()
        self.locker = nil
    end

    if LockerUtil.mutexList[self.mutexName] then
        LockerUtil.mutexList[self.mutexName] = nil
    end
end

function LockerUtil:lock()
    return self.locker:lock() == 0
end

function LockerUtil:unlock()
    return self.locker:unlock() == 0
end

function LockerUtil:deleteAll()
    for k, v in pairs(LockerUtil.mutexList) do
        v:delete();
    end
end

if (...) == nil then
    local testLocker = LockerUtil:new("testLocker")
    print("testLocker:",testLocker)
    testLocker:lock()
    print("locking...")
    testLocker:unlock()
    testLocker:delete()
end

return LockerUtil
