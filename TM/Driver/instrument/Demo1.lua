print("< Demo1 > Load instrument.Demo1.lua....")

local Demo1 = {}
local TcpClient       = require("console.TcpClient")
local time_utils      = require("utils.time_utils")
local uuid            = require("utils.uuid")
local common          = require("utils.common")
local BitWise         = require("utils.BitWise")

Demo1.Terminator = "\r\n"
Demo1.version = ""
Demo1.netCom = TcpClient:new("deviceName")
    
function Demo1.open(addrOrCom)
  Demo1.netCom:setDetectString(Demo1.Terminator)
  Demo1.netCom:setTerminalString(Demo1.Terminator)
  return Demo1.netCom:open(addrOrCom)
end

function Demo1.close()
  return Demo1.netCom:close()
end

local function sendReceive(data,timeout)
  -- body
  local cmd = string.format("[%s]%s%s",string.sub(uuid(),25,36),tostring(data),Demo1.Terminator)
  if Demo1.netCom:isOpen() then
    local ret = Demo1.netCom:sendReceive(cmd,timeout or 3500)
    return ret
  end

  print("Demo1->>sendReceive cmd :",cmd,"do not connect to Demo1 Board")
  return nil
end

local function writeString(data)
  -- body
  if Demo1.netCom:isOpen() then
    local cmd = string.format("[%s]%s%s",string.sub(uuid(),25,36),tostring(data),Demo1.Terminator)
    print("Demo1->>writeString :",cmd)
    return Demo1.netCom:writeString(cmd)
  end

  print("Demo1->>writeString : do not connect to Demo1 Board")
  return 0
end

local function checkResponse(result)
  local result = string.match(tostring(result),"DONE")
  return (result ~= nil)
end

local function connect(cmdBit)

  local cmd = tostring(cmdBit)
  local cnt = #common.split(cmd,",")
  cmd = "io set("..tostring(cnt)..","..cmd..")"

  local ret = sendReceive(cmd)
  return checkResponse(ret)
end


function Demo1.switchRelay(bitsStr)
  if bitsStr == nil then
    return "--FAIL--invalid bitsStr"
  end

  local cmdBit = string.gsub(tostring(bitsStr),";",",")
  local cmd = tostring(cmdBit)
  local cnt = #common.split(cmd,",")
  cmd = "io set("..tostring(cnt)..","..cmd..")"

  local ret = sendReceive(cmd)
  return checkResponse(ret)
end

function Demo1.clearBuffer()
  print("Demo1->>clearBuffer()")
  return Demo1.netCom:clearBuffer()
end

print("< Demo1 > Load Demo1 driver successful!")

return Demo1