print("< RF52832 > Load instrument.RF52832.lua....")
local ZmqDevice = require("console.ZmqDevice")
require("libGlobal");
local RF52832 = ZmqDevice:inherit()
local func_open = RF52832.open
local CRC = require("utils.CRC")
local crc_ccitt = CRC.makePredefineFunc("crc-ccitt-false")
local time_utils = require("utils.time_utils")
local common = require("utils.common")
-- local TMSync = require("TestContext.TMSync")
-- local OTADriver = require("instrument.OTA")
RF52832.UUIDTab = {}
RF52832.CHARTab = {}

RF52832.scanDeviceList = {}
RF52832.connectDeviceList = {}
RF52832.pairDeviceList = {}
RF52832.atATmode = false
RF52832.isWriteDebugLog = false

RF52832.locker = InstrumentLocker()
RF52832.locker:createInstrumentLocker("RF52832")
RF52832.type = "serial"
RF52832.nameList = {
    BLEDevice = "RF52832_deviceName" -- Object name  = Device name
};
local TX_UUID = "7F3F7804A412417DBDFBD4E70434E501"
local RX_UUID = "7F3F7804A412417DBDFBD4E70234E501"
local TX_UUID_M3_READ = "8CA1BB5A0DF931A38E42194E020003E5"
local RX_UUID_M3_WRITE = "8CA1BB5A0DF931A38E42194E030003E5"
--[[

    open() -->  init() --> entryATCmdMode() --> scanDevicesWithTimeout() --> connectDeviceRSSI() --> exitATCmdMode()

    close();

]]

local function getValueBy(dataList, attribute, a_value, targetAttribute)
    local value 
    print("get " ..targetAttribute.. " value from with: " ..attribute.. " >> " ..a_value)
    for _, info in ipairs(dataList) do
        for key, k_value in pairs(info) do
            if key == attribute and k_value == a_value then
                value = info[targetAttribute]
            end
        end
    end
    return value
end

function RF52832:entryATCmdModeEx()
    self:setTerminalString("")
    self:setDetectString("\r\n")
    local recv = self:sendReceive("+++", 1000)
    self:setTerminalString("\r\n")
    if string.match(recv, "OK") then
        self:setDetectString("OK\r\n")
        self.atATmode = true
        return 'done'
    else
        recv = self:sendReceive("AT+STATUS?", 1000)
        if string.match(recv, "OK") then
            self:setDetectString("OK\r\n")
            self.atATmode = true
            return 'done'
        elseif string.find(recv,"ERROR") or recv == "" then
            return self:reconnectATCmdMode()
        end
    end
end

function RF52832:getBLEDeviceName()
    self:setTerminalString("\r\n")
    self:writeString("AT+NAME?");
    self:waitForString(500);
    return self:readString()
end

function RF52832:openByComName(deviceName)
    self.locker:lockInstrument()
    local ret = self:getDeviceComList()
    self:setDetectString("\r\n")
    self:setTerminalString("")
    self:setSerialPort("115200,n,8,1")
    self:setFlowControl("None", true, false)
    self:openLogFile("C:\\vault\\Intelli_log\\uart_log\\ble.txt")
    -- print("ret:"..ret)
    local comlist = common.split(ret,";")
    local isSuccess = false
    for i=1,#comlist do
        if(string.find(comlist[i],"Silicon")) then
            local com = string.match(comlist[i],"Silicon Labs CP210x USB to UART Bridge %((.+)%)")
            print("try to connect"..com)
            local isOpen = self:open(com)
            if isOpen then
                local recv = self:entryATCmdModeEx()
                if string.match(recv, "done") then
                    self.atATmode = true
                    recv = self:getBLEDeviceName()
                    -- if recv == "" then
                    --     print("Retry to get device name")
                    --     recv = self:getBLEDeviceName()
                    -- end
                    local recvs = common.split(recv,"\r\n")
                    -- print("recvs[1]"..recvs[1])
                    recv = string.match(recvs[1],"%w+,(%w+)")
                    if recv then
                        self:writeString("AT+EXIT")
                        self.atATmode = false
                        isSuccess = true
                        print("BLE Connect Port:"..com)
                        break
                    else
                        self:close()
                    end                   
                end
            end 
            time_utils.delay(1000)
        end
    end
    self.locker:unlockInstrument()
    return isSuccess
end


function RF52832:open(addrOrCom)
    self:setDetectString("\r\n")
    self:setTerminalString("\r\n")
    self:setSerialPort("115200,n,8,1")
    self:setFlowControl("None", true, false)
    self:openLogFile("C:\\vault\\Intelli_log\\uart_log\\ble.txt")
    return func_open(self, addrOrCom)
end

function RF52832:atInit()
    if self:isOpen() then
        local tmp = ""
        self:entryATCmdMode()
        local role = self:getRole()
        if not string.match(role, "master") then
            print(">>set master and restart device")
            self:setRole("master")
        end

        --local recv = self:getConnectList()
        --if recv ~= nil then
            self:disconnectDevice()
        --end
        --recv = self:getPairList()
       -- if recv ~= nil then
        --    self:deletePair()
        --end
        self:enableUUIDScan(true)
        --self:exitATCmdMode()
        --print(">>exit AT mode, init finish")
    else
        return "FAIL"
    end
end

--[[
    Description: 
        restart ble device, device will exit AT mode.

    Param:
        nil

    Return:
        string, 'done' if success
]]

function RF52832:restart()
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmd = "AT+RESTART"
    self:setDetectString("DEVICE START\r\n")
    local recv = self:sendReceive(cmd, 3000)
    self:setDetectString("\r\n")
    if recv and string.match(recv, "DEVICE START") then
        self.atATmode = false
        return "done"
    else
        error("RF52832.lua: restart fail")
    end
end



--[[
    Description: 
        entry AT mode

    Param:
        nil

    Return:
        string, 'done' if success
]]
function RF52832:entryATCmdMode()
    if self.atATmode then
        return 'done'
    end

    self:setTerminalString("")
    self:setDetectString("\r\n")
    local recv = self:sendReceive("+++", 1000)
    self:setTerminalString("\r\n")
    if string.match(recv, "OK") then
        self:setDetectString("OK\r\n")
        self.atATmode = true
        return 'done'
    else
        recv = self:sendReceive("AT+STATUS?", 1000)
        if string.match(recv, "OK") then
            self:setDetectString("OK\r\n")
            self.atATmode = true
            return 'done'
        elseif string.find(recv,"ERROR") or recv == "" then
            return self:reconnectATCmdMode()
        end
    end
end

function RF52832:reconnectATCmdMode()
    self:sendReceive("AT+EXIT", 2000)
    self:setTerminalString("")
    -- self:sendReceive("AT+RESTART", 2000)
    local recv = self:sendReceive("+++", 1000)
    if string.match(recv,"OK") then
        return 'done'
    end

    return ""
end

--[[
    Description: 
        exit AT mode
        
    Param:
        nil

    Return:
        string, 'done' if success
]]
function RF52832:exitATCmdMode()
    if not self.atATmode then
        return 'done'
    end
    local cmd = "AT+EXIT"
    self:setDetectString("OK")
    local recv = self:sendReceive(cmd, 3000)
    if recv and string.match(recv, "OK") then
        self:setTerminalString("")
        self.atATmode = false
        self:setDetectString("\r\n")
        return "done"
    else
        error("RF52832.lua: exitATCmdMode error")
    end
end

--[[
    Description: 
        get device status
        
    Param:
        nil

    Return:
        boolean, true
]]
function RF52832:getStatus()
    local cmd = "AT+STATUS?"
    local recv = self:sendReceive(cmd, 1000)
    if recv ~= "" then
        if string.match(recv, "AT%+STATUS=1") then
            return true
        else
            return false
        end
    else
        error("RF52832.lua:getStatus receive nil")
    end     
end

--[[
    Description: 
        get device role
        
    Param:
        nil

    Return:
        string, ['slave', 'master', 'slave_and_master', 'beacon']
]]
function RF52832:getRole()
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local roleTab = {"slave", "master", "slave_and_master", "beacon"}
    local cmd = "AT+ROLE?"
    local recv = self:sendReceive(cmd, 1000)
    local role
    if recv and recv ~= "" then
        role = tonumber(string.match(recv, "AT%+ROLE=(%d)"))+1
        role = roleTab[role]
        assert(recv, "unknown role:"..role)
        print(">>>role",role)
    end
    return role
end

--[[
    Description: 
        set device role
        
    Param:
        role, string, ['slave', 'master', 'slave_and_master', 'beacon']

    Return:
        string, done
]]
function RF52832:setRole(role)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local roleTab = {slave = "0", master = "1", slave_and_master = "2", beacon = "3"}
    local cmd = "AT+ROLE=" .. roleTab[role]
    local recv = self:sendReceive(cmd, 3000)
    if recv and string.match(recv, "OK") then
        self:restart()
        self:entryATCmdMode()
        return "done"
    else
        error("RF52832.lua: setRole error")
    end
end

local function sortByRSSI(a,b)
    return (tonumber(a.rssi)>tonumber(b.rssi))
end
--[[
    Description: 
        scan device until timeout over.

        handle      macAddr         rssi      deviceName
        0       53:60:52:A4:3E:66   -67     RF-STAR-SMMT 
        1       43:D5:CF:24:60:94   -58     RF-STAR-ABCD 
        2       21:DD:7C:E3:99:B5   -71     RFstar_99B5 
        3       5D:61:9B:78:2E:5E   -83     RFstar_2E5E
        
    Param:
        timeout, number, unit seconds.

    Return:
        list, {handle, macAddr, rssi, deviceName}
]]
-- function RF52832:scanDevicesWithTimeout(timeout)
--     if not self.atATmode then
--         self:entryATCmdMode()
--     end

--     local cmd = "AT+SCAN=1,"..tonumber(timeout)
--     self:clearBuffer()
--     self:setDetectString("Enso+")
--     -- self:writeString(cmd)
--     -- time_utils.delay(5000)
--     -- local recv = self:waitReadString(timeout*1000)

--     -- self:setDetectString("OK\r\n")
--     self.scanDeviceList = {}
--     local startTime = time_utils.get_unix_time_ms()
--     while time_utils.get_time_delta_ms(startTime) < 10000 do
--         local recv = self:sendReceive(cmd,timeout*1000)
--         for handle, macAddr, rssi, deviceName in string.gmatch(recv, "(%d+)%s+([%w:]+)%s+(%-?%d+)%s+(Enso%+)") do
--             self.scanDeviceList[handle+1] = {handle = handle, macAddr = macAddr, rssi = rssi, deviceName = deviceName}
--             print(">>scan:",handle .. " " .. macAddr .. " " .. rssi .. " " .. deviceName)
--         end
--         if tonumber(self.scanDeviceList[#self.scanDeviceList]["rssi"]) >= -60 then
--             break
--         end
--     end
--     table.sort( self.scanDeviceList, sortByRSSI)
--     return self.scanDeviceList
-- end
function RF52832:scanDevicesWithTimeout(timeout)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    self:clearBuffer()
    local cmd = "AT+SCAN=1,"..tonumber(timeout)
    self:clearBuffer()
    -- self:setDetectString("Enso+")
    self:writeString(cmd)
    self:setDetectString("OK\r\n")
    self:waitReadString(500)
    self:setDetectString("\n")
    time_utils.delay(100)
    local recv = self:waitReadString(timeout*1000)
    print("RECV",recv)
    -- self:setDetectString("OK\r\n")
    self.scanDeviceList = {} 
    for handle, macAddr, rssi, deviceName in string.gmatch(recv, "(%d+)%s+([%w:]+)%s+(%-?%d+)%s+(TC51BB.-%-C.-)\n") do
        self.scanDeviceList[#self.scanDeviceList+1] = {handle = handle, macAddr = macAddr, rssi = rssi, deviceName = deviceName}
        print(">>scan:",handle .. " " .. macAddr .. " " .. rssi .. " " .. deviceName)
    end
    table.sort( self.scanDeviceList, sortByRSSI)
    return self.scanDeviceList
end

--[[
    Description:
        pair devices with passkey.

    Param:
        handle: number, connect handle, reference to AT+CNT_LIST
        passkey: string, passkey

    Example:
        self:pairWithPassKey(0,"123456")

    Return:
        return 'done' if pair successfully

]]
function RF52832:pairWithPassKey(handle, passkey)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local handle = handle and tostring(handle)
    local cmd = "AT+PASSKEY=" ..tostring(handle).. "," ..passkey
    self:setDetectString("SUCCESS")
    local recv = self:readString()
    if string.match("ENTER THE PAIRING PASSWORD") then
        self:setDetectString("BONDING COMPLETED")
        self:sendReceive(cmd, 5000)
    end
    self:setDetectString("OK\r\n")
    local recv = self:getPairList()
end

--[[
    Description:
        get pair device list.

    Param:
        nil

    Example:
        self:pairWithPassKey(0,"123456")

    Return:
        list, pairList

        handle            macAddr
         0          FF:1C:2B:D1:4C:BD 
         1          EB:71:5B:DE:08:87

]]
function RF52832:getPairList()
    local cmd = "AT+PAIR_LIST"
    local recv = self:sendReceive(cmd, 3000)
    if string.match(recv, "NULL") then
        return nil
    end
    for handle, macAddr in string.gmatch(recv, "(%d)%((%w)+%)") do
        table.insert(self.pairDeviceList, {handle=handle, macAddr=macAddr})
    end
    return self.pairDeviceList
end


--[[
    Description:
        delete device in pairList

    Param:
        handle, number, pair-handle, reference to "AT+PAIR_LIST", 
                if param 'handle' is nil, means delete all devices in pairList.

    Example:
        self:deletePair()

    Return:
        'done'

]]
function RF52832:deletePair(handle)
    local cmd
    if not handle then
        cmd = "AT+PAIR_DEL=ALL"
    else
        cmd = "AT+PAIR_DEL=" ..tostring(handle)
    end
    local pairList = self:getPairList()
    
    self:sendReceive(cmd, 1000)
    if pairList ~= nil then
        self:setDetectString("DISCONNECTED")
        self:waitReadString(3000)

    end
    return 'done'
end

function RF52832:setUUID(cnt_handle, response)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local tx_handle, rx_handle = nil, nil
    for chanHandle, uuid in string.gmatch(response, "%-CHAR:(%d+) UUID:(%w+),[%w%s%,]+;") do
        if string.match(uuid, TX_UUID_M3_READ) then
            tx_handle = chanHandle
        elseif string.match(uuid, RX_UUID_M3_WRITE) then
            rx_handle = chanHandle
        end
    end
    local cmd = "AT+TRX_CHAN=" ..tostring(cnt_handle).. "," ..tostring(tx_handle).. "," ..tostring(rx_handle)
    local recv = self:sendReceive(cmd, 3000)
    return 'done'  
end

function RF52832:setUUID_M3(cnt_handle, response)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local tx_handle, rx_handle = nil, nil
    for chanHandle, uuid in string.gmatch(response, "%-CHAR:(%d+) UUID:(%w+),[%w%s%,]+;") do
        if string.match(uuid, TX_UUID) then
            tx_handle = chanHandle
        elseif string.match(uuid, RX_UUID) then
            rx_handle = chanHandle
        end
    end
    local cmd = "AT+TRX_CHAN=" ..tostring(cnt_handle).. "," ..tostring(tx_handle).. "," ..tostring(rx_handle)
    local recv = self:sendReceive(cmd, 3000)
    return 'done'  
end

function RF52832:enableUUIDScan(state)
    local cmd = "AT+UUID_SCAN?"
    local recv = self:sendReceive(cmd, 3000)
    local isEnabled = tonumber(string.match(recv, "AT%+UUID_SCAN=(%d)"))
    if state then
        if isEnabled ~= 1 then
            cmd = "AT+UUID_SCAN=1"
            self:sendReceive(cmd, 3000)
        end
    else
        if isEnabled == 1 then
            cmd = "AT+UUID_SCAN=0"
            self:sendReceive(cmd, 3000)
        end
    end
    return 'done'
end 

--[[
    Description: 
        connect device by handle with timeout, and pair with slave device. only for master device.
        need to scanDevice before connectDevice
        
    Param:
        byhandle, boolean, connect device by handle or mac address.
        handleOrMacAddr, string, scan-handle, reference to "AT+SCAN".
                         string, slave-device mac address.
        passkey, string, slave device's passkey to pair.
        timeout, number, unit ms.

    Return:
        list, {handle, macAddr, rssi, deviceName}
]]
function RF52832:connectDevice(byhandle, handleOrMacAddr, passkey, timeout)
    local timeout = timeout or 3000
    if not self.atATmode then
        self:entryATCmdMode()
    end
    -- if #self.scanDeviceList == 0 then
    --     return "SCAN NO DEVICE"
    -- end
    local cmd = ""
    if byhandle then
        cmd = "AT+CONNECT=" .. tostring(handleOrMacAddr)
    else
        cmd = "AT+CONNECT=," .. handleOrMacAddr
    end
    self:setDetectString("SUCCESS")
    local chanRecv = self:sendReceive(cmd, 15000)

    if chanRecv then
        for uuid in string.gmatch(chanRecv,"%-(.-)\n") do
            table.insert(self.UUIDTab , uuid)
        end
    else
        print("--FAIL-- chanRecv is error")
        return false
    end

    for i,v in pairs(self.UUIDTab) do
        local char = string.match(self.UUIDTab[i],"CHAR:(%d+)")
        if char then
            char = tonumber(char)
            self.CHARTab[char] = self.UUIDTab[i]
        end
    end

    local macAddr, cnthandle = string.match(chanRecv, "([%w:]+)%s+CONNECTED%s+(%d+)")
    print(">>>connect recv:", macAddr, cnthandle)

    if macAddr then
        local cmd = "AT+PASSKEY=" ..tostring(cnthandle).. "," ..passkey
        if string.match(chanRecv, "ENTER THE PAIRING PASSWORD") then
            self:setDetectString("BONDING COMPLETED")
            self:sendReceive(cmd, 3000)
        end        
        self:setDetectString("OK\r\n")
        self:setUUID(cnthandle, chanRecv)
        return 'done'
    else
        error("RF52832.lua: connectDevice error, not found macAddr")
    end
end

--[[
    Description: 
        connect device which has strongest signal. 
        once call this function, scanDeviceList will be sort base on rssi
        
    Param:
        nil

    Return:
        string, done
]]
function RF52832:connectDeviceRSSI(passkey)
    if self.scanDeviceList == nil or #self.scanDeviceList == 0 then
        return "SCAN NO DEVICE"
    end
    print(">>rssi strongest: hanlde:"..self.scanDeviceList[1].handle.. " macAddr:"..self.scanDeviceList[1].macAddr.. 
                                " rssi:"..self.scanDeviceList[1].rssi.. " deviceName:"..self.scanDeviceList[1].deviceName)
    return self:connectDevice(true, self.scanDeviceList[1].handle, passkey)
end


--[[
    Description: 
        get RSSI of device scanned base on handle/macAddr/deviceName

    Param:
        attribute, string, [handle, macAddr, deviceName]
        value: string, attribute value

    Example:
        self:getLevelBy('handle', '0')

    Return:
        level, number, rssi value, fail return nil
    
]]
function RF52832:getLevelBy(attribute, value)
    return tonumber(getValueBy(self.scanDeviceList, attribute, value, 'rssi'))
end

function RF52832:getMacAddr(attribute, value)
    return getValueBy(self.scanDeviceList, attribute, value, 'macAddr')
end
--[[
    Description: 
        show connected devices information.

    Param:
        nil

    Return:
        list, connectDeviceList

        handle      macAddr
        0       FF:1C:2B:D1:4C:BD 
        1       EB:71:5B:DE:08:87
    
]]
function RF52832:getConnectList()
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmd = "AT+CNT_LIST"
    local ret = self:sendReceive(cmd, 5000)
    if ret then
        if not string.match(ret, "AT%+CNT_LIST=NULL") then
            for handle, macAddr in string.gmatch(ret, "(%d+)%s+%(([%w:]+)%)") do
                self.connectDeviceList[tonumber(handle)+1] = macAddr
                print(handle, macAddr)
            end
            return self.connectDeviceList
        else
            return nil
        end        
    else
        error("RF52832.lua: show devices error")
    end
end

--[[
    Description: 
        disconnect device base on handle, 
        if param 'role' and 'handle' nil, mean disconnect all connected devices

    Param:
        role, number, 0:slave, 1:master, 2:slave_and_master
        handle, number, connect-handle, reference to "AT+CNT_LIST"

    Return:
        string, done
    
]]
function RF52832:disconnectDevice(role, handle)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmd, recv = nil, nil 
    if (not role) and (not handle) then
        cmd = "AT+DISCONNECT"
    else
        cmd = "AT+DISCONNECT="..tostring(role)..","..tostring(handle)
    end
    self:setDetectString("OK\r\n")
    recv = self:sendReceive(cmd, 1000)
    return 'done'
end

--[[
    Description: 
        make sure ble module disconnect all devices before close serial device.

    Param:
        nil

    Return:
        string, done
    
]]
function RF52832:disconnectAll()
    if not self.atATmode then
        self:entryATCmdMode()
    end
    self:deletePair()
    self:disconnectDevice()
    self:exitATCmdMode()
    print(">>>close serialport") 
    return 'done'
end


--[[
    Description: 
        send command in production mode.

        command                         command-byte        additional-command-data             response
        get-msp-serial-number               0x11                        -                   1byte   - 0xD1(ack)
                                                                                            8bytes  - serial
        get-battery-state-of-charge         0x12                        -                   1byte   - 0xD2(ack)
                                                                                            2bytes  - battery level
        get-amplitude                       0x02                        -                   1byte   - 0xC2(ack)
                                                                                            2bytes  - amplitude
        increase-amplitude                  0xA1                        -                   0xD7 0x10 -error if device is locked
                                                                                            otherwise no response
        decrease-amplitude                  0xA2                        -                   0xD7 0x10 -error if device is locked
                                                                                            otherwise no response
        get-treatment-mode                  0x01                        -                   1byte   - 0xC1(ack)
                                                                                            2bytes  - treatment mode:
                                                                                                0x00 0x00 -- off
                                                                                                0x00 0x04 -- on
                                                                                                0x00 0x03 -- ramping
                                                                                                0x00 0x08 -- probing
        set-streament-mode                  0x81                0x00,0x01 --treatment on    0xD7 0x10 -error if device is locked
                                                                                            otherwise no response
                                                                0x00,0x00 --treatment off   0xD7 0x10 -error if device is locked
                                                                                            otherwise no response
        unlock-treatment                    0x96                password(8 bytes)           0xD6 0x00 -success
                                                                                            0xD6 0x01 -error
        set-system-time                     0x8A                Time(4 bytes)                       -
        get-system-time                     0x0A                        -                   1byte   - 0xCA(ack)
                                                                                            4bytes  - time
        get-msp-fw-version                  0x10                        -                   1byte   - 0xD0(ack)
                                                                                            14bytes - version data:
                                                                                                0xD0 0x90(marker)
                                                                                                Version major(1byte)
                                                                                                Version minor(1byte)
                                                                                                Version patch(1byte)
                                                                                                Git SHA(9bytes)
        enter-ship-mode                     0x9C                        -                           -

    Param:
        byte_array, list, data byte array. command-byte + additional-command-data

    Example:
        self:sendByteArrayReceive({0x11})           --get-msp-serial-number
        self:sendByteArrayReceive({0x81,0x00,0x00}) --treatment off

    Return:
        string, hex data string
    
]]
function RF52832:sendCommandByteReceive(byte_array, recv_length)
    local dataTab = {}
    for k,v in ipairs(byte_array) do
        dataTab[k] = byte_array[k]
    end
    --[[calculate code : crc-ccitt-false
        N command bytes(length of command byte and additionl) + 2 bytes + byte_array
        eg: calculate '0x81,0x00,0x00' >> crc_ccitt({0x05, 0x81, 0x00, 0x00})
    ]]
    table.insert(dataTab, 1, tonumber(string.format("0x%x",#byte_array+2))) -- 2byte crc code
    local crc_code = string.format("%04x", tonumber(crc_ccitt(dataTab)))
    -- print("crccode", crc_code)
    local hexString = ""
    for k,v in ipairs(byte_array) do
        hexString = hexString .. string.format("%02x", v)
    end
    --{0x81,0x00, 0x00}
    --810000

    local dataString = hexString .. crc_code
    local hexCmdString = ""
    for i=1,#dataString do
        if i%2 ~= 0 then
            local cmd = string.sub(dataString,i,i + 1)
            hexCmdString = hexCmdString.." 0x"..cmd
        end      
    end
    print("send command hexString:", hexCmdString)
    local recv = ""
    self:setDetectLength(recv_length)
    local recv = self:sendReceiveHex(hexCmdString, 3000)
    return recv
end

function RF52832:sendCommandByteReceive_M3(hexString,recv_length)
    -- local hexString = ""
    -- for k,v in ipairs(cmdList) do
    --     hexString = hexString .. string.format("%02x", v)
    -- end
    --{0x81,0x00, 0x00}
    --810000

    -- local dataString = hexString..byte_array
    -- local hexCmdString = ""
    -- for i=1,#dataString do
    --     if i%2 ~= 0 then
    --         local cmd = string.sub(dataString,i,i + 1)
    --         hexCmdString = hexCmdString.." 0x"..cmd
    --     end      
    -- end
    -- print("send command hexString:", hexCmdString)
    -- local recv = ""
    self:setTerminalString("")
    time_utils.delay(1000)
    self:setDetectLength(recv_length)
    local recv = self:sendReceiveHex(hexString, 3000)
    return recv
end

function RF52832:sendCommandByte(byte_array, recv_length)
    local dataTab = {}
    for k,v in ipairs(byte_array) do
        dataTab[k] = byte_array[k]
    end
    --[[calculate code : crc-ccitt-false
        N command bytes(length of command byte and additionl) + 2 bytes + byte_array
        eg: calculate '0x81,0x00,0x00' >> crc_ccitt({0x05, 0x81, 0x00, 0x00})
    ]]
    table.insert(dataTab, 1, tonumber(string.format("0x%x",#byte_array+2))) -- 2byte crc code
    local crc_code = string.format("%04x", tonumber(crc_ccitt(dataTab)))
    -- print("crccode", crc_code)
    local hexString = ""
    for k,v in ipairs(byte_array) do
        hexString = hexString .. string.format("%02x", v)
    end
    --{0x81,0x00, 0x00}
    --810000

    local dataString = hexString .. crc_code
    local hexCmdString = ""
    for i=1,#dataString do
        if i%2 ~= 0 then
            local cmd = string.sub(dataString,i,i + 1)
            hexCmdString = hexCmdString.." 0x"..cmd
        end      
    end
    print("send command hexString:", hexCmdString)
    return self:writeHexString(hexCmdString, 3000)
end

function RF52832:getBLEinfo(type, uuid)
    local type = tostring(type)
    -- local cmd,cmd2,cmd3  = ""
    local cmd,cmd2 = ""
    local data = ""
    local uuid = uuid
    local status = ""
    local uuidnum = nil
    local UUID_WR = "AT+TRX_CHAN=1,11,12"
    if type == "readcharge" or uuid == "192A" then
        status = "CHANGE ASCAII"
        uuid = "192A"
    elseif type == "readsn" then
        uuid = "252A"
        -- cmd = "AT+READ_UUID=1,7"
    elseif type == "readble" then
        uuid = "262A"
        -- cmd = "AT+READ_UUID=1,8"
    elseif type == "readfirmware" then
        uuid = "272A"
        -- cmd = "AT+READ_UUID=1,9"
    elseif type == "readdevtime" or uuid == "0500" then
        status = "CHANGE ASCAII"
        uuid = "E050003E5"
        -- cmd  = "AT+READ_UUID=1,14"
        -- cmd2 = "AT+TRX_CHAN=1,14"
        -- cmd2 = "AT+TRX_CHAN=1,"
        -- cmd3 = "AT+TRX_CHAN=1,11,12"
    --[[else
        print("--FAIL--cmd is error")
        return false--]]
    end

    for i,v in pairs(self.CHARTab) do
        local uuidcontent = string.match(v,"UUID:(%w+)%,")
        if string.find(uuidcontent,uuid) then
            uuidnum = i
        end
    end

    if uuidnum then
        cmd  = "AT+READ_UUID=1," .. uuidnum
    else
        print("--FAIL-- uuidnum is nil")
    end

    if cmd2 and uuidnum then
        cmd2 = cmd2  .. uuidnum
        self:clearBuffer();
        self:writeString(cmd2)
        time_utils.delay(1500)
        local recv2 = self:readString()
        if string.find(recv2,"OK") then
            print(":-) rec2:",recv2)
        else
            print("--FAIL--AT+TRX_CHAN")
            return false
        end
    end

    self:clearBuffer();
    self:writeString(cmd)
    time_utils.delay(1500)
    local recv = self:readString()

    if string.find(recv,"OK") then
        data = string.match(recv,"OUTPUT_BLE_DATA\r\n(.+)OK")
        print(":-) data1",data)
        if status == "CHANGE ASCAII" then
            if data then
                data = string.byte(data)
            end
            print(":-) data2",data)
        end
    else
        print(cmd .." --FAIL-- recv is error")
        return false
    end

    -- if cmd3 then
    self:clearBuffer();
    self:writeString(UUID_WR)
    time_utils.delay(1500)
    local recv3 = self:readString()
    if string.find(recv3,"OK") then
        print(":-) rec3:",recv3)
    else
        print("--FAIL--AT+TRX_CHAN=1,11,12")
        return false
    end
    -- end

    return data
end

function RF52832:scanDevicesByObserver(macAddr,keyWord,RSSIlimit,hexString,timeout)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmdParam = string.gsub(macAddr..keyWord..RSSIlimit..hexString,"-","")
    local cmdParamLength = #cmdParam
    local cmd = "AT+OBSERVER=1,"..cmdParamLength..","..macAddr..","..keyWord..","..RSSIlimit..","..hexString..","
    print(cmd)
    self:clearBuffer()
    self:setDetectString("ADV")
    local recv = self:sendReceive(cmd, timeout*1000)
    local RSSI = string.match(recv,".+RSSI%:(.-)%,")
    print("RSSI："..RSSI)
    self:setDetectString("\n")
    self:clearBuffer()
    self:sendReceive("AT+OBSERVER=0", timeout*1000)
    self:clearBuffer()
    return RSSI
end
print("< RF52832 > Load instrument.RF52832.lua Success")


function RF52832:OTA(macAddr,firmware,BLEObj)
    -- Bind BLE notification to RF52832
    -- if not self.atATmode then
    --     self:entryATCmdMode()
    -- end
    self:setDetectString("\r\n");
    ret = self:sendReceive("AT+TRX_CHAN=1,26,26",5000)
    time_utils.delay(1000)
    ret = self:sendReceive("AT+EXIT",3000)
    time_utils.delay(1000)
    self:setDetectLength(4)
    -- Start OTA process
    local result = OTADriver.OTA(macAddr,firmware,BLEObj)
    self:setTerminalString("")
    self.atATmode = false
    self:entryATCmdMode()
    self:deletePair()
    self:exitATCmdMode()
    self:clearBuffer()
    return result
end

function RF52832:connectTC51(byhandle, handleOrMacAddr, passkey, timeout)
    local timeout = timeout or 3000
    if not self.atATmode then
        self:entryATCmdMode()
    end
    -- if #self.scanDeviceList == 0 then
    --     return "SCAN NO DEVICE"
    -- end
    local cmd = ""
    if byhandle then
        cmd = "AT+CONNECT=" .. tostring(handleOrMacAddr)
    else
        cmd = "AT+CONNECT=," .. handleOrMacAddr
    end
    self:setDetectString("SUCCESS")
    local chanRecv = self:sendReceive(cmd, 15000)

    if chanRecv then
        for uuid in string.gmatch(chanRecv,"%-(.-)\n") do
            table.insert(self.UUIDTab , uuid)
        end
    else
        print("--FAIL-- chanRecv is error")
        return false
    end

    for i,v in pairs(self.UUIDTab) do
        local char = string.match(self.UUIDTab[i],"CHAR:(%d+)")
        if char then
            char = tonumber(char)
            self.CHARTab[char] = self.UUIDTab[i]
        end
    end

    -- local macAddr, cnthandle = string.match(chanRecv, "([%w:]+)%s+CONNECTED%s+(%d+)")
    local macAddr, cnthandle = handleOrMacAddr, 1
    print(">>>connect recv:", macAddr, cnthandle)

    if macAddr then     
        self:setDetectString("OK\r\n")
        local TRX_cmd = "AT+TRX_CHAN=" .."1".. "," .."11".. "," .."11"
        local recv = self:sendReceive(TRX_cmd, 3000)
        return 'done'
    else
        error("RF52832.lua: connectDevice error, not found macAddr")
    end
end

function RF52832:getTC51macAddr(timeout)
    if not self.atATmode then
        self:entryATCmdMode()
    end
    local cmd = "AT+SCAN=1,"..tonumber(timeout)
    self:clearBuffer()
    -- self:setDetectString("Enso+")
    self:writeString(cmd)
    self:setDetectString("OK\r\n")
    self:waitReadString(500)
    self:setDetectString("\n")
    time_utils.delay(200)
    local recv = self:waitReadString(timeout*1000)
    print("@RECV",recv)
    -- local macAddr = recv:match("([%a%d][%a%d]:[%a%d][%a%d]:[%a%d][%a%d]:[%a%d][%a%d]:[%a%d][%a%d]:[%a%d][%a%d])")
    -- print("macAddr= " .. macAddr)
    self.scanDeviceList = {} 
    local file = io.open("D:/2.txt", "w+")
    for handle, macAddr, rssi, deviceName in string.gmatch(recv, "(%d+)%s+([%w:]+)%s+(%-?%d+)%s+(TC51BB.-%-C.-)\n") do
        self.scanDeviceList[#self.scanDeviceList+1] = {handle = handle, macAddr = macAddr, rssi = rssi, deviceName = deviceName}
        print(">>scan:",handle .. " " .. macAddr .. " " .. rssi .. " " .. deviceName)
        file:write(macAddr.."#"..rssi)
    end
    file:close()
    table.sort( self.scanDeviceList, sortByRSSI)
    return self.scanDeviceList
end

return RF52832
