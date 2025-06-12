print("< SMU_COMM > Load instrument.SMU_COMM.lua....")
local SMU_COMM = {};
local sequence_utils = require("utils.sequence_utils")
local smu = require("instrument.smu");
-- local common = require("functions.common");
-- local mtcp = require ("functions.MTCP_DLL");
local global = require "functions.global"
local Math = require("functions.Math");

local SMU_DATA = {};
SMU_COMM.SkipSMU = false;
SMU_COMM.isAbs = false;
-- SMU_COMM.voltage = 0;
-- SMU_COMM.Current = 0;
function SMU_COMM.ClearBuffer(sequence)
  -- body
  SMU_COMM.SkipSMU = false;
end

function SMU_COMM.Open(sequence)
  return smu.Open()
end

function SMU_COMM.SetSkipFlag(sequence)
  -- body
  if sequence and sequence.param1 and sequence.param2 then
    local value1 = tonumber(sequence.param1);
    local value2 = tonumber(sequence.param2);
    if value1 and value2 then
      SMU_COMM.SkipSMU = value1 < value2;
      return (SMU_COMM.SkipSMU and "Skip") or "NotSkip";
    elseif tostring(value1) == "LAST_CURR" then
      SMU_COMM.SkipSMU = SMU_DATA["curr"] < (value2/1e6);
      return (SMU_COMM.SkipSMU and "Skip") or "NotSkip";
    else
      print("SMU_COMM.SetSkipFlag: invalid param1 or param2");
      return false;
    end
  elseif sequence then
    if sequence.param1 == true then
      SMU_COMM.SkipSMU = true;
    else
      SMU_COMM.SkipSMU = false;
    end

    return true;
  end

  print("SMU_COMM.SetSkipFlag: lost param");
  return false;
end

SMU_COMM.MeasureNPLC = 0.1;
function SMU_COMM.SetMeasureNPLC(sequence)
  -- body
  if sequence and sequence.param1 then
    if tonumber(sequence.param1) then
      SMU_COMM.MeasureNPLC = tonumber(sequence.param1);
      print("smuComm->>SetMeasureNPLC:set SMU Measure NPLC",SMU_COMM.MeasureNPLC);
      return true;
    else
      print("smuComm->>SetMeasureNPLC:invalid NPLC");
      return "--FAIL--invalid NPLC,number expected";
    end
  else
    return "--FAIL--invalid param1";
  end
end

function SMU_COMM.SetCurrentAbs(sequence)
  local isAbs = (sequence and sequence.param1 and tonumber(sequence.param1)) or 0;
  if isAbs == 0 then
    SMU_COMM.isAbs  = false;
  else
    SMU_COMM.isAbs  = true;
  end
  return true;
end

function SMU_COMM.MeasureV(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureV:skip test")
    return "Skip"
  end

  local rang_v = nil;
  if sequence and sequence.param1 and tonumber(sequence.param1) then
    rang_v = tonumber(sequence.param1);
  end

  local _NPLC = SMU_COMM.MeasureNPLC;
  if sequence and sequence.param2 and tonumber(sequence.param2) then
    _NPLC = tonumber(sequence.param2);
  end
  
  local volt = smu.MeasureV(rang_v,_NPLC);
  if volt == -999 then
    print("SMU_COMM->>MeasureV: get voltage fail"); 
    SMU_DATA["volt"] = 0;
    return "--FAIL--0";
  end

  SMU_DATA["volt"] = volt;
  if sequence and sequence.unit then
    return sequence_utils.convert_units(volt, "V", sequence.unit)
  else
    print("smuComm->>MeasureV :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureV_Mult(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureV_Mult:skip test")
    return "Skip"
  end

  if sequence.param1 == nil then
    print("SMU_COMM->>MeasureV_Mult: no param1");
    SMU_DATA["volt"] = 0; 
    SMU_DATA["volt_raw"] = nil;
    return "--FAIL--0";
  end

  local _NPLC = SMU_COMM.MeasureNPLC;
  
  local volt,raw_data = smu.MeasureV_Mult(tonumber(sequence.param1),sequence.param2,_NPLC);
  if volt == -999 then
    print("SMU_COMM->>MeasureV_Mult: get voltage fail");
    SMU_DATA["volt"] = 0; 
    SMU_DATA["volt_raw"] = nil;
    return "--FAIL--0";
  end

  SMU_DATA["volt"] = volt;
  SMU_DATA["volt_raw"] = raw_data;
  -- SMU_COMM.voltage = math.abs(volt);
  if sequence and sequence.unit then
    return sequence_utils.convert_units(volt, "V", sequence.unit)
  else
    print("smuComm->>MeasureV_Mult :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureI(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureI:skip test")
    return "Skip"
  end

  local rang_i = nil;
  if sequence and sequence.param1 and tonumber(sequence.param1) then
    rang_i = tonumber(sequence.param1);
  end

  local _NPLC = SMU_COMM.MeasureNPLC;
  if sequence and sequence.param2 and tonumber(sequence.param2) then
    _NPLC = tonumber(sequence.param2);
  end

  local curr = smu.MeasureI(rang_i,_NPLC);
  if curr == -999 then
    print("SMU_COMM->>MeasureI: get current fail");
    SMU_DATA["curr"] = 0; 
    return "--FAIL--0";
  end

  if SMU_COMM.isAbs then
    SMU_DATA["curr"] = math.abs(curr);
  else
    SMU_DATA["curr"] = curr;
  end
  if sequence and sequence.unit then
    return sequence_utils.convert_units(SMU_DATA["curr"], "A", sequence.unit)
  else
    print("smuComm->>MeasureI :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureI_Mult(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureI_Mult:skip test")
    return "Skip"
  end

  if sequence.param1 == nil then
    print("SMU_COMM->>MeasureI_Mult: no param1");
    SMU_DATA["curr"] = 0; 
    SMU_DATA["curr_raw"] = nil;
    return "--FAIL--0";
  end

  local _NPLC = SMU_COMM.MeasureNPLC;

  local curr,raw_data = nil, nil
  local retryTimes = 3
  for i=1,retryTimes do
    curr,raw_data = smu.MeasureI_Mult(tonumber(sequence.param1),sequence.param2,_NPLC);
    if curr and curr ~= -999 then
      break
    end
  end
  
  if curr == -999 then
    print("SMU_COMM->>MeasureI_Mult: get current fail");
    SMU_DATA["curr"] = 0; 
    SMU_DATA["curr_raw"] = nil;
    return "--FAIL--0";
  end

  SMU_DATA["curr_raw"] = raw_data;
  -- SMU_COMM.Current = math.abs(curr);
  if SMU_COMM.isAbs then
    SMU_DATA["curr"] = math.abs(curr);
  else
    SMU_DATA["curr"] = curr;
  end
  if sequence and sequence.unit then
    return sequence_utils.convert_units(SMU_DATA["curr"], "A", sequence.unit)
  else
    print("smuComm->>MeasureI_Mult :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureI(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureI:skip test")
    return "Skip"
  end

  local rang_i = nil;
  if sequence and sequence.param1 and tonumber(sequence.param1) then
    rang_i = tonumber(sequence.param1);
  end

  local _NPLC = SMU_COMM.MeasureNPLC;
  if sequence and sequence.param2 and tonumber(sequence.param2) then
    _NPLC = tonumber(sequence.param2);
  end

  local curr = smu.MeasureI(rang_i,_NPLC);
  if curr == -999 then
    print("SMU_COMM->>MeasureI: get current fail");
    SMU_DATA["curr"] = 0; 
    return "--FAIL--0";
  end

  if SMU_COMM.isAbs then
    SMU_DATA["curr"] = math.abs(curr);
  else
    SMU_DATA["curr"] = curr;
  end
  if sequence and sequence.unit then
    return sequence_utils.convert_units(SMU_DATA["curr"], "A", sequence.unit)
  else
    print("smuComm->>MeasureI :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureI_Mult_Avg(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureI_Mult:skip test")
    return "Skip"
  end

  if sequence.param1 == nil then
    print("SMU_COMM->>MeasureI_Mult: no param1");
    SMU_DATA["curr"] = 0; 
    SMU_DATA["curr_raw"] = nil;
    return "--FAIL--0";
  end
  local _NPLC, count, times = string.match(sequence.param1,"(.-);(.-);(.-);")
  print("NPLC:".._NPLC.." count:"..count.. " times:".. times)

  if _NPLC == nil or _NPLC == "" then
    _NPLC = SMU_COMM.MeasureNPLC;
  end

  local curr,raw_data = nil, nil
  local retryTimes = 3
  local curr_sum = 0
  for i=1, times do
    for i=1,retryTimes do
      curr,raw_data = smu.MeasureI_Mult(tonumber(count),sequence.param2,tonumber(_NPLC));
      if curr and curr ~= -999 then
        break
      end
    end
    curr_sum = curr_sum + curr
  end

  curr = curr_sum/times
  
  if curr == -999 then
    print("SMU_COMM->>MeasureI_Mult: get current fail");
    SMU_DATA["curr"] = 0; 
    SMU_DATA["curr_raw"] = nil;
    return "--FAIL--0";
  end

  SMU_DATA["curr_raw"] = raw_data;
  -- SMU_COMM.Current = math.abs(curr);
  if SMU_COMM.isAbs then
    SMU_DATA["curr"] = math.abs(curr);
  else
    SMU_DATA["curr"] = curr;
  end
  if sequence and sequence.unit then
    return sequence_utils.convert_units(SMU_DATA["curr"], "A", sequence.unit)
  else
    print("smuComm->>MeasureI_Mult :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureR(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureR:skip test")
    return "Skip"
  end

  local rang_v = nil;
  local rang_i = nil;
  if sequence and sequence.param1 then
    local tab = common.split(sequence.param1,";");
    if tab[1] then
      rang_v = tonumber(tab[1]);
    end

    if tab[2] then
      rang_i = tonumber(tab[2]);
    end
  end

  local _NPLC = SMU_COMM.MeasureNPLC;
  if sequence and sequence.param2 and tonumber(sequence.param2) then
    _NPLC = tonumber(sequence.param2);
  end

  local res = smu.MeasureR(rang_v,rang_i,_NPLC);
  if res == -999 then
    print("SMU_COMM->>MeasureR: get resistance fail");
    SMU_DATA["res"] = 0; 
    return "--FAIL--0";
  end

  SMU_DATA["res"] = res;
  if sequence and sequence.unit then
    return sequence_utils.convert_units(res, "Ohm", sequence.unit)
  else
    print("smuComm->>MeasureR :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.MeasureR_Mult(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MeasureR_Mult:skip test")
    return "Skip"
  end

  if sequence.param1 == nil then
    print("SMU_COMM->>MeasureR_Mult: no param1");
    SMU_DATA["res"] = 0; 
    SMU_DATA["res_raw"] = nil;
    return "--FAIL--0";
  end

  local rang_v = nil;
  local rang_i = nil;
  if sequence and sequence.param2 then
    local tab = common.split(sequence.param2,";");
    if tab[1] then
      rang_v = tonumber(tab[1]);
    end

    if tab[2] then
      rang_i = tonumber(tab[2]);
    end
  end

  local _NPLC = SMU_COMM.MeasureNPLC;

  local res,raw_data = smu.MeasureR_Mult(tonumber(sequence.param1),rang_v,rang_i,_NPLC);
  if res == -999 then
    print("SMU_COMM->>MeasureR_Mult: get current fail");
    SMU_DATA["res"] = 0; 
    SMU_DATA["res_raw"] = nil;
    return "--FAIL--0";
  end

  SMU_DATA["res"] = res;
  SMU_DATA["res_raw"] = common.split(raw_data,",");
  if sequence and sequence.unit then
    return sequence_utils.convert_units(SMU_DATA["res"], "OHM", sequence.unit)
  else
    print("smuComm->>MeasureR_Mult :invalid unit");
    return "--FAIL--0"; 
  end

  return "--FAIL--0";
end

function SMU_COMM.GetSMURawData(sequence)
  local key = string.lower(tostring(sequence and sequence.param1));
  local index = tonumber(tostring(sequence and sequence.param2));
  if key == "curr_raw" or key == "volt_raw" or key == "res_raw" then
    if index and SMU_DATA[key] and SMU_DATA[key][index] then

      local unit = "V";
      if key == "curr_raw" then
        unit = "A";
      elseif key == "volt_raw" then
        unit = "V";
      elseif key == "res_raw" then
        unit = "OHM";
      end

      if sequence and sequence.unit then
        return sequence_utils.convert_units(tonumber(SMU_DATA[key][index]), unit, sequence.unit)
      else
        print("smuComm->>GetSMURawData :invalid unit");
        return "--FAIL--0"; 
      end
    else
      print("smuComm->>GetSMURawData :invalid index");
      return "--FAIL--invalid index"
    end
  else
    print("smuComm->>GetSMURawData :invalid key");
    return "--FAIL--invalid key";
  end
end

function SMU_COMM.CalculatorOhm(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.CalculatorOhm:skip test")
    return "Skip"
  end

  if SMU_DATA["volt"] ~= 0 and SMU_DATA["curr"] ~= 0 then
  	  if sequence and sequence.unit then
        SMU_DATA[tostring(sequence.param1 or "res")] = SMU_DATA["volt"]/SMU_DATA["curr"];
      	return  sequence_utils.convert_units(SMU_DATA["volt"]/SMU_DATA["curr"], "OHM", sequence.unit);--SMU_DATA["volt"]/SMU_DATA["curr"]
  	  else
  	  	print("smuComm->>CalculatorOhm :invalid unit");
  		  return false; 
  	  end
  end

  print("smuComm->>CalculatorOhm :invalid voltage or current value");
  return false; 
end

function SMU_COMM.MinusOhm(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.MinusOhm:skip test")
    return "Skip"
  end

  if sequence.param1 and sequence.param2 then
      if sequence and sequence.unit then
        local data1 = tonumber(sequence.param1) or SMU_DATA[tostring(sequence.param1)];
        local data2 = tonumber(sequence.param2) or SMU_DATA[tostring(sequence.param2)];
        if data1 == nil or data2 == nil then
          print("smuComm->>MinusOhm :invalid data for key1 or key2");
          return false;  
        end
        return  sequence_utils.convert_units(data1 - data2, "OHM", sequence.unit);
      else
        print("smuComm->>MinusOhm :invalid unit");
        return false; 
      end
  end

  print("smuComm->>MinusOhm :invalid param1 or param2 value");
  return false; 
end

SMU_COMM.SenseMode = 4;
function SMU_COMM.SetSenseMode(sequence)
  -- body
  if sequence and sequence.param1 then
    if tonumber(sequence.param1) == 2 then
      SMU_COMM.SenseMode = 2;
      print("smuComm->>SetSenseMode:set SMU as local sense mode(2-wire)");
      return "2-wire";
    else
      SMU_COMM.SenseMode = 4;
      print("smuComm->>SetSenseMode:set SMU as remote sense mode(4-wire)");
      return "4-wire";
    end
  else
    return "--FAIL--invalid param1";
  end
end

SMU_COMM.SourceVRange = 0;
function SMU_COMM.SetSourceVRange(sequence)
  -- body
  if sequence and sequence.param1 and tonumber(sequence.param1) then

      SMU_COMM.SourceVRange = tonumber(sequence.param1) ;
      print("smuComm->>SetSourceVRange:",tostring(sequence.param1));
      return true;
  else
    return "--FAIL--invalid param1";
  end
end

SMU_COMM.SourceIRange = 0;
function SMU_COMM.SetSourceIRange(sequence)
  -- body
  if sequence and sequence.param1 and tonumber(sequence.param1) then

      SMU_COMM.SourceIRange = tonumber(sequence.param1) ;
      print("smuComm->>SetSourceIRange:",tostring(sequence.param1));
      return true;
  else
    return "--FAIL--invalid param1";
  end
end

function SMU_COMM.DCIOutput(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.DCIOutput:skip test")
    return "Skip"
  end

  if sequence and sequence.param1 then
    local curr = tonumber(sequence.param1)
    -- SMU_COMM.Current = tonumber(sequence.param1);
    local voltageLimit = CONFIG.SMU_VOLT_MAX
    if(tonumber(sequence.param2) ~= nil and tonumber(sequence.param2) <= CONFIG.SMU_VOLT_MAX) then 
      voltageLimit = tonumber(sequence.param2)
    end     
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= -0.1 then
      smu.DCIOutput(curr,voltageLimit,SMU_COMM.SenseMode,SMU_COMM.SourceIRange);
      return true;
    else
      print("smuComm->>DCIOutput : invalid current param");
      return false;
    end
  end

  print("smuComm->>DCIOutput : no current param");
  return false; 
end

function SMU_COMM.DCVOutput(sequence)
  -- body
  if SMU_COMM.SkipSMU then
    print("SMU_COMM.DCVOutput:skip test")
    return "Skip"
  end

  if sequence and sequence.param1 then
    local volt = tonumber(sequence.param1)
    -- SMU_COMM.voltage = tonumber(sequence.param1);
    local currentLimit = CONFIG.SMU_CURR_MAX
    if(tonumber(sequence.param2) ~= nil and tonumber(sequence.param2) <= CONFIG.SMU_CURR_MAX) then 
      currentLimit = tonumber(sequence.param2)
    end  

    if volt and volt <= CONFIG.SMU_VOLT_MAX and volt >= 0 then
      smu.DCVOutput(volt,currentLimit,SMU_COMM.SenseMode,SMU_COMM.SourceVRange);
      return true;
    else
      print("smuComm->>DCVOutput : invalid voltage param");
      return false;
    end
  end

  print("smuComm->>DCVOutput : no voltage param");
  return false; 
end

-- function SMU_COMM.GetResistance(sequence)
--   -- body
--   local RES = matSMU_COMM.voltage / SMU_COMM.Current;
--   SMU_COMM.voltage = 0;
--   SMU_COMM.Current = 0;
--   return sequence_utils.convert_units(RES, "ohm", sequence.unit or "ohm")
-- end

local voltWithoutDCR = {};
function SMU_COMM.GetPulseVoltCurr(sequence)
  -- body
  if sequence and sequence.param1 then
    local key = string.upper(tostring(sequence.param1));
    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end
    if num and num > 0 then
      if key == "PULSEVOLT" or key == "PULSECURR" then
        local volStr,curStr = smu.GetPulseData();
        local tmp;
        if key == "PULSEVOLT" then
          tmp = common.split(volStr,",");
        end

        if key == "PULSECURR" then
          tmp = common.split(curStr,",");
        end

        if tmp == nil or tmp == "nil" then
          print("smuComm->>GetPulseVoltCurr : get raw data nil");
          return false;
        end
        
        local ret = {};
        -- if num > #tmp then
        --   num = #tmp;
        -- end
        for i=1,num do
          if i <= #tmp then
            if tonumber(tmp[i]) ~= nil then
              ret[i] = tmp[i];
            else
              ret[i] = 0;
            end
          else
            break;
          end
        end

        if #ret == 0 then
          print("smuComm->>GetPulseVoltCurr : get raw data fail");
          return false;
        end
        return table.concat(ret,",")
      elseif key == "AVERVOLT" or key == "AVERCURR"  then
        local volStr,curStr = smu.GetPulseData();
        local tmp;
        if key == "AVERVOLT" then
          tmp = common.split(volStr,",");
        end

        if key == "AVERCURR" then
          tmp = common.split(curStr,",");
        end

        if tmp == nil or tmp == "nil" then
          print("smuComm->>GetPulseVoltCurr : get raw data nil");
          return false;
        end

        local ret = {};
        for i=1,num do
          if i <= #tmp then
            if tonumber(tmp[i]) ~= nil then
              ret[i] = tmp[i];
            else
              ret[i] = 0;
            end
          else
            break;
          end
        end

        local sum = 0;
        for i,v in ipairs(ret) do
          -- print(i,v)
          sum = sum + tonumber(v);
        end
        sum = sum/(#ret);

        if key == "AVERVOLT" then
          voltWithoutDCR["volt"] = sum;
          if sequence.unit then
            return sequence_utils.convert_units(sum, "V", sequence.unit)
          end
        elseif key == "AVERCURR" then
          voltWithoutDCR["curr"] = sum;
          if sequence.unit then
            return sequence_utils.convert_units(sum, "A", sequence.unit)
          end
        end

        return sum;
      elseif  key == "VOLT_NO_DCR" then

        local dcr_value = global.get_dcr({unit="OHM"});
        voltWithoutDCR["volt_no_dcr"] = voltWithoutDCR["volt"] - (dcr_value * voltWithoutDCR["curr"]);
        
        if sequence.unit then
            return sequence_utils.convert_units(voltWithoutDCR["volt_no_dcr"], "V", sequence.unit)
        end
        return voltWithoutDCR["volt_no_dcr"];
      elseif key == "IF_DIFF" then
        return (voltWithoutDCR["curr"] - mtcp.driverCurr) * 1000;
      elseif string.find(key,"IF_%a%a%a%a_MA") then --key == "IF_EMCT_MA" or key == "IF_VTST_MA" or key == "IF_FLDP_MA" or key == "IF_CONO_MA" then
        return voltWithoutDCR["curr"] * 1000 - (mtcp.DataFromMtcp[key] or 0);
      elseif string.find(key,"VF_%a%a%a%a_V") then--key == "VF_VCAL_V" or key == "VF_VTST_V" or key == "VF_FLDP_V" or key == "VF_CONO_V" then
        return (voltWithoutDCR["volt_no_dcr"] - (mtcp.DataFromMtcp[key] or 0)) * 1000;
      else
        print("smuComm->>GetPulseVoltCurr : invalid param1",key);
        return false;
      end
    else
      print("smuComm->>GetPulseVoltCurr : invalid param2",num);
      return false;
    end
  end

  print("smuComm->>GetPulseVoltCurr : no param1");
  return false; 
end

--pulse_number=1;pulse_width=0.009;pulse_freq=69;pulse_level=0.2;pulse_all_measure_delay=300e-6;pulse_nplc=0.001;pulse_all_measure_points=8;pulse_all_measure_interal=20e-6;pulse_dio_trigger_type=1;print_raw_data=1;
function SMU_COMM.ConfigPulse(sequence)
  local string = sequence.param1;

  local param_table = {"pulse_number","pulse_width","pulse_freq","pulse_level","pulse_all_measure_delay","pulse_nplc","pulse_all_measure_points","pulse_all_measure_interal","pulse_dio_trigger_type","print_raw_data","measure_number"}
  for i=1, #param_table do
    local params = 0;
    params = string.match(string,param_table[i].."=(.-);")
    print(param_table[i]..":"..tostring(params))
    if (params) then param_table[i] = params end
  end
  
  smu.ConfigPulse(param_table[1],param_table[2],param_table[3],param_table[4],param_table[5],param_table[6],param_table[7],param_table[8],param_table[9],param_table[10],param_table[11])
  return true
end

function SMU_COMM.CurrentPulseOutput(sequence)
  if sequence and sequence.param1 then
    local curr;
    if sequence.param1 == "VCAL_CHECK" then
      curr = mtcp.driverCurr;
    else
      curr = tonumber(sequence.param1);
    end

    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end

    print("SMU_COMM->>CurrentPulseOutput : Current and number :",curr,num);
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= 0 then
      -- smu.ReSetDefaultPulseConfig();
      SMU_DATA["volt"],SMU_DATA["curr"] = smu.PulseCurrentOutput(num,curr);
      print("SMU_COMM->>CurrentPulseOutput : number , curr",num,curr);
      return true;
    end
    print("SMU_COMM->>CurrentPulseOutput : no current param or invalid param!");
    return false;
  else
    print("SMU_COMM->>CurrentPulseOutput : no param1!");
    return false;
  end

end

--currpulsewithouttrigger
function SMU_COMM.PulseWithoutTrigger(sequence)
  if sequence and sequence.param1 then
    local curr;
    if sequence.param1 == "VCAL_CHECK" then
      curr = mtcp.driverCurr;
    else
      curr = tonumber(sequence.param1);
    end

    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end

    print("SMU_COMM->>PulseWithoutTrigger : Current and number :",curr,num);
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= 0 then
      -- smu.ReSetDefaultPulseConfig();
      SMU_DATA["volt"],SMU_DATA["curr"] = smu.PulseCurrentOutput(num,curr,0,0);
      print("SMU_COMM->>PulseWithoutTrigger : number , curr",num,curr);
      return true;
    end
    print("SMU_COMM->>PulseWithoutTrigger : no current param or invalid param!");
    return false;
  else
    print("SMU_COMM->>PulseWithoutTrigger : no param1!");
    return false;
  end

end

function SMU_COMM.CurrentPulseWithoutData(sequence)
  if sequence and sequence.param1 then
    local curr;
    if sequence.param1 == "VCAL_CHECK" then
      curr = mtcp.driverCurr;
    else
      curr = tonumber(sequence.param1);
    end

    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end

    print("SMU_COMM->>CurrentPulseWithoutData : Current and number :",curr,num);
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= 0 then
      -- smu.ReSetDefaultPulseConfig();
      smu.PulseWithoutData(num,curr);
      print("SMU_COMM->>CurrentPulseWithoutData : number , curr",num,curr);
      return true;
    end
    print("SMU_COMM->>CurrentPulseWithoutData : no current param or invalid param!");
    return false;
  else
    print("SMU_COMM->>CurrentPulseWithoutData : no param1!");
    return false;
  end

end

function SMU_COMM.CurrentPulseTrigger(sequence)
  if sequence and sequence.param1 then
    local curr;
    if sequence.param1 == "VCAL_CHECK" then
      curr = mtcp.driverCurr;
    else
      curr = tonumber(sequence.param1);
    end

    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end

    print("SMU_COMM->>CurrentPulseTrigger : Current and number :",curr,num);
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= 0 then
      -- smu.ReSetDefaultPulseConfig();
      smu.PulseSetup(num,curr,0,1);
      smu.PulseTrigger(1);
      print("SMU_COMM->>CurrentPulseTrigger : number , curr",num,curr);
      return true;
    end
    print("SMU_COMM->>CurrentPulseTrigger : no current param or invalid param!");
    return false;
  else
    print("SMU_COMM->>CurrentPulseTrigger : no param1!");
    return false;
  end

end

function SMU_COMM.MeasureVoltCurr(sequence)
  local timeout = 2000;
  if sequence and sequence.param1 then
    local temp = tonumber(sequence.param1);
    -- if temp and temp > 1500 and temp < 5500 then
      timeout = temp;
    -- end
  end

  SMU_DATA["volt"],SMU_DATA["curr"] = smu.GetPulseSequenceData(timeout);
  if SMU_DATA["volt"] == nil then
    print("SMU_COMM->>MeasureVoltCurr : get volt ,curr fail",volt,curr);
    return false
  end

  print("SMU_COMM->>MeasureVoltCurr : volt , curr",SMU_DATA["volt"],SMU_DATA["curr"]);
  return true
end

function SMU_COMM.GetAverageVoltCurr(sequence)
  -- body
  if sequence and sequence.param1 then
    local key = string.lower(sequence.param1);
    if key == "volt" or key == "curr" then
      if sequence.unit then
        if key == "volt" then
          return sequence_utils.convert_units(SMU_DATA["volt"], "V", sequence.unit)
        elseif key == "curr" then
          return sequence_utils.convert_units(SMU_DATA["curr"], "A", sequence.unit)
        end
      else
        print("SMU_COMM->>GetAverageVoltCurr : invalid unit!");
        return false;
      end
    else
      print("SMU_COMM->>GetAverageVoltCurr : invalid param!");
      return false;
    end
  end

  print("SMU_COMM->>GetAverageVoltCurr : no param!");
  return false;
end

function SMU_COMM.CurrentPulseTriggerPM(sequence)
  if sequence and sequence.param1 then
    local curr;
    if sequence.param1 == "VCAL_CHECK" then
      curr = mtcp.driverCurr;
    else
      curr = tonumber(sequence.param1);
    end

    local num = CONFIG.SMU_PULSE_NUM;
    if sequence.param2 and tonumber(sequence.param2) then
      num = tonumber(sequence.param2)
    end

    print("SMU_COMM->>CurrentPulseTriggerPM : Current and number :",curr,num);
    if curr and curr < CONFIG.SMU_CURR_MAX and curr >= 0 then
      -- smu.ReSetDefaultPulseConfig();
      print("SMU_COMM->>CurrentPulseTriggerPM : number , curr",num,curr);
      smu.PulseCurrentOutput(num,curr,0,0,num,1);
      return true;
    end
    print("SMU_COMM->>CurrentPulseTriggerPM : no current param or invalid param!");
    return false;
  else
    print("SMU_COMM->>CurrentPulseTriggerPM : no param1!");
    return false;
  end

end

function SMU_COMM.SwitchHighCapMode(sequence)
  if sequence and sequence.param1 then
    local enable = 0;
    if sequence.param1 == "ENABLE" then
      enable = 1;
    end

    print("SMU_COMM->>SwitchHighCapMode : Set SMU high cap :",enable);
    return smu.SetHighCapMode(enable);

  else
    print("SMU_COMM->>SwitchHighCapMode : no param1!");
    return false;
  end

end

function SMU_COMM.GetRawData(sequence)
  if sequence and sequence.param1 then
    local raw_volt,raw_curr,raw_time = smu.GetRawData();
    local key = string.upper(tostring(sequence.param1));
    if key == "CURR" then
      return raw_curr;
    elseif key == "VOLT" then
      return raw_volt;
    elseif key == "TIME" then
      return raw_time;
    end

    return "--FAIL--invalid param1";
  else
    print("SMU_COMM->>GetRawData : no param1!");
    return false;
  end

end

function SMU_COMM.SetSMUHighResOffMode(sequence)
  smu.SetSMUHighResOffMode();
  return true;
end

function SMU_COMM.ClearMultBuffer(sequence)
  SMU_DATA["volt_mult"] = nil;
  SMU_DATA["curr_mult"] = nil;
  SMU_DATA["res_mult"] = nil;
  SMU_DATA["volt_mult"] = {}
  SMU_DATA["curr_mult"] = {}
  SMU_DATA["res_mult"] = {}
  return true;
end

function SMU_COMM.MeasureV_Mult_Ex(sequence)
  local volt_data = SMU_COMM.MeasureV_Mult(sequence);
  SMU_DATA["volt_mult"][#SMU_DATA["volt_mult"]+1] = SMU_DATA["volt"];
  return volt_data;
end

function SMU_COMM.MeasureI_Mult_Ex(sequence)
  local curr_data = SMU_COMM.MeasureI_Mult(sequence);
  SMU_DATA["curr_mult"][#SMU_DATA["curr_mult"]+1] = SMU_DATA["curr"];
  return curr_data;
end

function SMU_COMM.CalculatorOhm_Ex( sequence)
  local res_data = SMU_COMM.CalculatorOhm(sequence);
  SMU_DATA["res_mult"][#SMU_DATA["res_mult"]+1] = SMU_DATA["res"];
  return res_data;
end

function SMU_COMM.GetAverageData(sequence)
  local key = tostring(sequence and sequence.param1);
  if key == "volt" then
    local temp = Math.Mean(SMU_DATA["volt_mult"]);
    return  sequence_utils.convert_units(temp,"V", sequence.unit or "V");
  elseif key == "curr" then
    local temp = Math.Mean(SMU_DATA["curr_mult"]);
    return  sequence_utils.convert_units(temp,"A", sequence.unit or "A");
  elseif key == "res" then
    local temp = Math.Mean(SMU_DATA["res_mult"]);
    return  sequence_utils.convert_units(temp,"OHM", sequence.unit or "OHM");
  else
    return "--FAIL--invalid param1"
  end
end

function SMU_COMM.sendRecieve(sequence)
  local cmd = sequence and sequence.param1
  if not cmd then 
    return false
  end
  return smu.sendReceive("", cmd.."\r\n", 3000)
end

print("< smuComm > Load instrument.smuComm.lua Success")

return SMU_COMM;