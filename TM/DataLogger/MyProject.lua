local _MyProject = {};

-- local MtcpClient = require("MtcpRepClient")
-- local tc = require("TestContext.TestContext");

function _MyProject:ResolveMessage(MsgTime,MsgContent)
	-- body
	-- local stationName = tostring(tc:GetStationName());
	--local stationStage = tc:GetStationStage();
	-- if string.find(stationName,"PROX") then
	-- 	MtcpClient.Port = 61822;
	-- elseif string.find(stationName,"LIV") then
	-- 	MtcpClient.Port = 61824;
	-- elseif string.find(stationName,"MRR") then
	-- 	MtcpClient.Port = 61828;
	-- elseif string.find(stationName,"DA") then
	-- 	MtcpClient.Port = 61826;
	-- end
	-- MtcpClient:ResolveMessage(MsgTime,MsgContent);
end

return _MyProject;