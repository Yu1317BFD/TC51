local M = {};
-- package.cpath = package.cpath..";"..".\\?.dll"
require("libTcpServer");
local luaTcpServerTable = {}

function M.CreateTcpServer(szDeviceName)
    if luaTcpServerTable[szDeviceName] then
        print("ZmqSerialPort->>CreateTcpServer : TcpServer Device has been existed : ", szDeviceName);
        return nil;
    end

    local Server = TcpServer:new();
    if Server then
        luaTcpServerTable[szDeviceName] = Server;
    end
    return Server;
end

function M.DeleteTcpServer(szDeviceName)
    local Server = luaTcpServerTable[szDeviceName]
    if Server == nil then
        print("DeleteTcpServer : can not fond device name(" .. szDeviceName .. ")\n");
        return;
    end

    luaTcpServerTable[szDeviceName] = nil;
    return -- Server:delete();
end

function M.DeleteAll()
    for k, v in pairs(M.luaTcpServerTable) do
        v:Close();
        -- v:delete();
    end
end

function M.SetLuaCallBack(szDeviceName, filePath, funcName)
    local Server = luaTcpServerTable[szDeviceName]
    if Server == nil then
        print("OpenTcpServer : can not fond device name(" .. szDeviceName .. ")\n");
        return false;
    end
    return Server:SetLuaCallBack(filePath, funcName);
end

function M.BindTcpServer(szDeviceName, remoteip, port)
    local Server = luaTcpServerTable[szDeviceName]
    if Server == nil then
        print("OpenTcpServer : can not fond device name(" .. szDeviceName .. ")\n");
        return false;
    end
    local ret = Server:Bind(remoteip, port);
    if ret == 0 then
        return true;
    else
        M.DeleteTcpServer(szDeviceName)
        return false;
    end
end

function M.AcceptTcpClient(szDeviceName)
    local Server = luaTcpServerTable[szDeviceName]
    if Server == nil then
        print("AcceptTcpClient : can not fond device name(" .. szDeviceName .. ")\n");
        return false;
    end
    return Server:Accept();
end

function M.UnBindTcpServer(szDeviceName)
    local Server = luaTcpServerTable[szDeviceName]
    if Server == nil then
        print("CloseTcpServer : can not fond device name(" .. szDeviceName .. ")\n");
        return;
    end
    return Server:UnBind();
end

-- local ServerName = "TcpServer"
-- M.CreateTcpServer(ServerName);
-- M.SetLuaCallBack(ServerName,"D:\\TestManager\\tcpServerTest\\luaTcpServer","RecvDataCallback");

-- print("bind result:",M.BindTcpServer(ServerName,"127.0.0.1",8899));

-- local client = nil;
-- while true do
-- 	local cmd = tostring(io.read());
-- 	if cmd == "unbind" then
-- 		M.UnBind(ServerName);
-- 	elseif cmd == "bind" then
-- 		print("bind result:",M.BindTcpServer(ServerName,"172.15.4.100",8899));
-- 	elseif cmd == "accept" then
-- 		client = M.AcceptTcpClient(ServerName);
-- 		print("accept result:",client);
-- 		if client then
-- 			client:WriteString("this is server ack");
-- 		end
-- 	elseif string.find(cmd,"send:") then
-- 		if client then
-- 			client:WriteString(string.sub(cmd,6,#cmd));
-- 		end
-- 	elseif cmd == "exit" then
-- 		UnBind(ServerName);
-- 		break;
-- 	end
-- end

return M
