local json = require("dkjson")
-- local visaSocket = require("console.TcpClient")
local ZmqDevice = require("console.ZmqDevice")
local visaSocket = ZmqDevice:inherit()
visaSocket.type = "libTcp"
visaSocket.nameList = {
    visaSocket = "visaSocket_deviceName"
}
local visaCorePath = JoinPath(JoinPath(JoinPath(CurrentDir(), "Tools"), "visaCore"), "commonVisa.py")
print(visaCorePath)
local visaDeviceList = {}

function visaSocket:new(deviceName)
    local instance = ZmqDevice:new(deviceName, "libTcp")
    setmetatable(instance, self)
    self.__index = self
    return instance
end

function visaSocket:_startServer()
	-- local visaServer = io.popen("python "..visaCorePath)  
	local handle = io.popen("start /B /min python your_server.py", "r")  -- Windows
	handle:close()
	print("python server lanuch now")
	return true
end


function visaSocket:_sendReceive(data)
	if not self:isOpen() then
		self:_startPyVisaClient()
	end
	local response = self:sendReceive(data,3000)
	local python_obj = json.decode(response)
	return python_obj
end


function visaSocket:_startPyVisaClient()
	-- client:connect("127.0.0.1", 1001)
    local addrOrComm = "127.0.0.1:2077"
    self:open(addrOrComm)
    self:setDetectString("\n")
    self:setTerminalString("")
	-- client:settimeout(5)
	return true
end


function visaSocket:_closeAllDevice()
	for device in ipairs(visaDeviceList) do
		self:disconnectVisaDevice(device)
	end
	return true
end


function visaSocket:connectVisaDevice(deviceName, resource)
	-- type: GPIB / other
	local python_obj  = self:_sendReceive(deviceName..";"..resource..";new_visa_device")
	table.insert(visaDeviceList, deviceName)
	local connect_obj = self:_sendReceive(deviceName..";connect_visa_device")
	local receData = connect_obj.data
	print(receData)
	return true
end


function visaSocket:disconnectVisaDevice(deviceName)
	local python_obj  = self:_sendReceive(deviceName..";disconnect_visa_device")
	if string.find(python_obj.data, "success") then
		return true
	end
	print(python_obj.data)
	return false
end
 
function visaSocket:sendRecvFromPython(deviceName,cmd)
	local python_obj  = self:_sendReceive(deviceName..";"..cmd..";send_receive")
	if string.find(python_obj.data, "receieve") then
		local reply = python_obj.device_reply
		print("receieve from "..deviceName.." : "..reply)
		return reply
	end
	return false
end


function visaSocket:sendToPython(deviceName,cmd)
	local python_obj  = self:_sendReceive(deviceName..";"..cmd..";send_only")
	if string.find(python_obj.data, "success") then
		local reply = python_obj.data
		print("receieve from "..deviceName.." : "..data)
		return reply
	end
	return false
end


function visaSocket:_getVisaDevice()
	local python_obj  = self:_sendReceive("get_visa_device")
	print(python_obj.data)
	print(table.concat(python_obj.device_list))
	return python_obj.device_list
end

-- local function _closeClient()
-- 	visaSocket:delete()
-- end


-- _startPyVisaClient()

return visaSocket








