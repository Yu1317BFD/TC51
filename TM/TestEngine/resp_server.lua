

local zpoller = require("lzmq.poller")
local zmq = require("lzmq")
local json = require("dkjson")
local dispatch = require("dispatch")
local seq_skip = require("seq_skip")

-- local pServer = require("project_server")
require("rpc_protocol")

local server = {}
--===========================--
-- Sequence resp server
--===========================--
function server:new(context, addr, publish)
    local protocol = JSONRPCProtocol()
    local poller = zpoller.new(1)
    local obj = {poller = poller}

    local sequence_zmq, err = context:socket(zmq.REP, {bind = addr})
    zassert(sequence_zmq, err)
    print("Create SEQUENCE ZMQ RESP at:",addr," sucessful.")

    poller:add(sequence_zmq, zmq.POLLIN, function() 
        local msg = sequence_zmq:recv()
        if args.echo ~=0 then print(" < Received > ", tostring(msg)) end

        publish.send("< Received > \t"..tostring(msg))
        msg = msg:gsub("<SLOT>", args.uut + 1)
        msg = msg:gsub("<UUT>", args.uut)
        
        -- if string.match(tostring(msg), '"method":%s*"start_test"') and cal.data then
        --     publish.send(tostring(cal.data))
        -- end

        local sendToSeqMsg = nil
        
        local err, msg_obj = pcall(protocol.parse_request, protocol, msg)

        if not msg_obj then
            sendToSeqMsg = json.encode({jsonrpc = "2.0", error = "request msg's format is error"})
        else
            local dispatch_result, result_value

            if msg_obj["method"] == "_my_rpc_server_is_ready" then
                dispatch_result = true
                result_value = "--PASS--"
            else
                if msg_obj["method"] == "start_test" or msg_obj["method"] == "end_test" then
                    seq_skip.clearAll()
                end

                local setFlagStatus, setFlagResult = true, true
                local skipMethod = type(msg_obj["param2"]) == "table" and msg_obj["param2"]["seqSkip"]
                if skipMethod then
                    setFlagStatus, setFlagResult = pcall(seq_skip.setFlag, msg_obj)
                end

                if not setFlagStatus then
                    result_value = tostring(setFlagResult)
                elseif seq_skip.isSkip() then
                    dispatch_result = true
                    result_value = "--SKIP--"
                else
                    dispatch_result, result_value = pcall(dispatch.dispatch_function, msg_obj)
                    
                    if skipMethod == "save" then
                        seq_skip.setContext({param1 = result_value, param2 = tostring(msg_obj["param2"]["source"])})
                    end
                end
            end
            
            if dispatch_result then
                sendToSeqMsg = msg_obj:respond(result_value):serialize()
            else
                sendToSeqMsg = msg_obj:error_respond(result_value):serialize()
            end


        end

        -- if string.match(tostring(msg), '"method":%s*"end_test"') then
        --     print('collectgarbage("collect")')
        --     collectgarbage("collect")
        -- end

        if args.echo ~=0 then print(" < Result > ", sendToSeqMsg) end
        publish.send("< Result > \t"..sendToSeqMsg)

        sequence_zmq:send(sendToSeqMsg)

        if msg_obj["method"] == "end_test" then
            collectgarbage("collect")
        end

        msg_obj = nil
        sendToSeqMsg = nil

    end)

    -- if args.uut == 0 then
    --     pServer:RegisterFixtureRepHandler(poller, context, publish);
    -- end

    setmetatable(obj, {__index = server})

    return obj
end



-- Process messages from both sockets
function server:run()
    print("TE is running now.")
    self.poller:start()
end


return server
