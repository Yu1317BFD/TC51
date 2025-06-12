-- package.cpath = package.cpath..";"..".\\?.dll"
-- package.cpath = package.cpath..";".."./?.dylib"
require("libTcpServer2Lua")
print("load libTcpServer2Lua.dylib")
local TcpClient = require("console.TcpClient")
local TcpServer = {}
TcpServer.deviceList = {}
TcpServer.deviceName = "BaseDevice"
TcpServer.version = "0.0.0"
TcpServer.terminal = "\r\n"
TcpServer.obj = nil

function TcpServer:getVersion()
    return libTcpServer2Lua.TcpServer2Lua.GetVersion()
end

function TcpServer:inherit()
    local clone = {}
    for k, v in pairs(self) do
        clone[k] = v
    end
    return clone
end

function TcpServer:new(deviceName)
    if TcpServer.deviceList[deviceName] then
        return TcpServer.deviceList[deviceName]
    end

    local clone = self:inherit()
    clone.deviceName = deviceName
    clone.obj = libTcpServer2Lua.TcpServer2Lua()
    TcpServer.deviceList[deviceName] = clone
    return clone
end

function TcpServer:delete()
    if self.obj then
        self.obj:UnBind()
        -- self.obj:delete()
        self.obj = nil
    end

    if TcpServer.deviceList[self.deviceName] then
        TcpServer.deviceList[self.deviceName] = nil
    end
end

function TcpServer:deleteAll()
    for k, v in pairs(TcpServer.deviceList) do
        v:UnBind()
        -- v:delete()
    end
end

function TcpServer:isBind()
    if self.obj == nil then
        print("TcpServer:isBind error: invoke 'new' to create instance first!");
        return false;
    end

    return self.obj:IsBind()
end

function TcpServer:bind(remoteip, port)
    if self.obj == nil then
        print("TcpServer:bind error: invoke 'new' to create instance first!");
        return false;
    end

    local isOK = self.obj:Bind(remoteip, port);
    if isOK == 0 then
        return true;
    else
        self:delete()
        return false;
    end
end

function TcpServer:accept(deviceName)
    if self.obj == nil then
        print("TcpServer:accept error: invoke 'new' to create instance first!");
        return nil
    end

    local client = self.obj:AcceptClient()
    if client then
        return TcpClient:new(deviceName or "", client)
    end
    return nil
end

function TcpServer:unBind()
    if self.obj == nil then
        print("TcpServer:unBind error: invoke 'new' to create instance first!");
        return nil
    end

    return self.obj:UnBind() == 0
end

if (...) == nil then
    local TestServer = TcpServer:new("TestTcpServer");
    local serverClient
    print("bind result:",TestServer:bind("127.0.0.1",7600));
    if TestServer:isBind() then
        local spliter = package.config:sub(1,1)
        while true do
            serverClient = TestServer:accept();
            print("accept result:",serverClient);
            if serverClient == nil then
                if spliter == "/" then -- macosx
                    os.execute("sleep 0.5")
                elseif spliter == "\\" then -- window
                    os.execute("powershell -command \"Start-Sleep -Milliseconds 500\" ")
                end
                print("wait client connection...")
            else
                break;
            end
        end

        serverClient:setDetectString(TestServer.terminal)
        serverClient:testEntry("")
        TestServer:unBind()
    end
    TestServer:delete()
end

return TcpServer
