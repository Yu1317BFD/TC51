local Version = {}
local json = require "dkjson"
require "pathManager"

Version.VersionData = {
	TMVersion = "V1.0.9",
	FWVersion = "0.0.0",
	XaiverVersion = "0.0.0",
	ECBVersion  = "0.0.0",
	FIXTUREID = "000",
};

function Version.GetVersionInfo(key)
	return Version.VersionData[key];
end

function Version.ReadVersionInfo()
	local jsonFile = JoinPath(JoinPath(CurrentDir(),"TesterConfig"),"versionlist.json")
	local fp = io.open(jsonFile,"r")
	if fp then
		local str = fp:read("*a")
		fp:close()
		print("\t< Get String From versionlist.jason > :",str);
		local CurrVer = json.decode(tostring(str)) or {};
		for k,v in pairs(CurrVer) do
			if k ~= "TMVersion" then
				Version.VersionData[k] = v;
			end
		end
		
		return true;
	end

	return false;
end

Version.ReadVersionInfo();

function Version.UpdateVersion(FWVersion,DllVersion,VisionVersion,XaiverVersion,TIBVersion,NIVersion,ECBVersion,FIXTUREID)
	-- body
	if FWVersion ~= nil then
		Version.VersionData.FWVersion = FWVersion
	end

	if VisionVersion ~= nil then
		Version.VersionData.VisionVersion = VisionVersion
	end

	if DllVersion ~= nil then
		Version.VersionData.DllVersion = DllVersion
	end

	if XaiverVersion ~= nil then
		Version.VersionData.XaiverVersion = XaiverVersion
	end

	if TIBVersion ~= nil then
		Version.VersionData.TIBVersion = TIBVersion
	end

	if NIVersion ~= nil then
		Version.VersionData.NIVersion = NIVersion
	end

	if ECBVersion ~= nil then
		Version.VersionData.ECBVersion = ECBVersion
	end

	if FIXTUREID ~= nil then
		Version.VersionData.FIXTUREID = FIXTUREID
	end

	local str = json.encode(Version.VersionData);
	local jsonFile = JoinPath(JoinPath(CurrentDir(),"TesterConfig"),"versionlist.json")
	local f = io.open(jsonFile,"w")
	if f then
		f:write(str);	
		f:flush();
		f:close();
	end

end

Version.UpdateVersion();

return Version
