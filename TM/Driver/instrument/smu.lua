local SMU_RS = {};
require("pathManager");
require("libGlobal");
print("This SMU Driver Version is V3.1.3");

local voltage_raw_buffer = {};
local current_raw_buffer = {};
local timestamp_raw_buffer = {};

local currPeak_str = "";
local voltPeak_str = "";

local time_utils = require("utils.time_utils");
local TMSync = require("TestContext.TMSync")
local locker = nil
local deviceName = "SMU_RS"
local channelTab = {
  "smua","smub"
}
local smuChannel = channelTab[args.id+1]
-- local ethernet_smu = require("console.ZmqTcpClient");

-- local stage = require("stationParse").stage;
-- local stationName = require("stationParse").station;

local port_setting = {name = "smu_socket",ip = "192.168.0.2", port = 5025};
local present_pulse_setting = {};
local frame_end_flag = "FrameEnd\r\n";
local connect_state = true;
local EnableHighCapMode = 0;

local function writeString(device, cmd)
    -- locker:lockInstrument()
    -- local isOK = func_writeString(self, cmd)
    local isOK = TMSync.SendRecv2SMU("switch_channel(\""..smuChannel.."\")",1000)
    if not string.find(isOK,frame_end_flag) then
      return false
    end
    time_utils.delay(50)
    isOK = TMSync.WriteString2SMU(cmd)
    -- locker:unlockInstrument()
    return isOK == "True"
end

function SMU_RS.sendReceive(device, cmd, timeout)
    -- locker:lockInstrument()
    -- local ret = func_sendReceive(self, cmd, timeout)
    local isOK = TMSync.SendRecv2SMU("switch_channel(\""..smuChannel.."\")",1000)
    if not string.find(isOK,frame_end_flag) then
      return false
    end
    time_utils.delay(50)
    local ret = TMSync.SendRecv2SMU(cmd, timeout)
    -- time_utils.delay(500)
    -- locker:unlockInstrument()
    print("SMU >>>>>>>>>>>>",ret)
    return ret
end

local function setDetectString(device, detectStr)
    -- locker:lockInstrument()
    -- local ret = func_sendReceive(self, cmd, timeout)
    local ret = TMSync.SetDetectString2SMU(detectStr)
    -- time_utils.delay(500)
    -- locker:unlockInstrument()
    return ret
end



SMU_RS.PULSE_TRIGGER_AT_START = 1;
SMU_RS.PULSE_TRIGGER_PER_PULSE = 0;

local DEFAULT_PULSE_NUMBER = CONFIG.SMU_PULSE_NUM;
local DEFAULT_PULSE_MEASURE_NUMBER = 10;
local DEFAULT_PULSE_WIDTH = CONFIG.SMU_PULSE_WIDTH;
local DEFAULT_PULSE_FREQ = CONFIG.SMU_PULSE_FREQ;
local DEFAULT_PULSE_LEVEL = 1;
local DEFAULT_PULSE_ALL_MEASURE_DELAY = 1e-3;
local DEFAULT_PULSE_NPLC = 0.015;
local DEFAULT_PULSE_ALL_MEASURE_POINTS = 10;
local DEFAULT_PULSE_ALL_MEASURE_INTERNAL = 0.5e-3;--1e-3
local DEFAULT_PULSE_DIO_TRIGGER_TYPE = SMU_RS.PULSE_TRIGGER_AT_START;
local DEFAULT_PULSE_PRINT_RAW_DATA = 1;

--add default pulse setting into the structure
present_pulse_setting.PULSE_NUMBER = DEFAULT_PULSE_NUMBER;
present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
present_pulse_setting.PULSE_WIDTH = DEFAULT_PULSE_WIDTH;
present_pulse_setting.PULSE_FREQ = DEFAULT_PULSE_FREQ;
present_pulse_setting.PULSE_LEVEL = DEFAULT_PULSE_LEVEL;
present_pulse_setting.PULSE_ALL_MEASURE_DELAY = DEFAULT_PULSE_ALL_MEASURE_DELAY;  
present_pulse_setting.PULSE_NPLC = DEFAULT_PULSE_NPLC;  
present_pulse_setting.PULSE_ALL_MEASURE_POINTS = DEFAULT_PULSE_ALL_MEASURE_POINTS;
present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL = DEFAULT_PULSE_ALL_MEASURE_INTERNAL;
present_pulse_setting.PULSE_DIO_TRYIGGER_TYPE = DEFAULT_DIO_TRIGGER_TYPE;
present_pulse_setting.PULSE_PRINT_RAW_DATA = DEFAULT_PULSE_PRINT_RAW_DATA;

local original_tsp_string = [[
  reset()
  loadscript pulseinterface
  reset()

  pulseinterfaceVersion = "V3.1.4"
  trim_pulse_number = 1;
  real_measure_pulses_number = 0;
  pulse_reading_cnt = 0;
  pulse_valid_number = 0;
  print("smu_pulse script "..pulseinterfaceVersion.."\r\n")

  smux = smux or smua

  frame_end_flag = "FrameEnd\r\n"

  function get_version()
    print("smu_pulse script "..pulseinterfaceVersion.."\r\n")
  end

  function measure_voltage(rangev,NPLC)
    local SMU = smux
    SMU.measure.nplc = NPLC
    if rangev ~= 0 then
      SMU.measure.autorangev =SMU.AUTORANGE_OFF
      SMU.measure.rangev = rangev
    else
      SMU.measure.autorangev = SMU.AUTORANGE_ON
    end
    format.data = format.ASCII
    print("VoltageStart:\r\n")
    print(SMU.measure.v())
    print("VoltageEnd\r\n")
    print(frame_end_flag)
  end

  function measure_voltage_mult(count,rangev,NPLC)
    print("measure_voltage_mult count,rangev: ", count,rangev)

    local SMU = smux
    format.data = format.ASCII
    SMU.measure.nplc = NPLC
    SMU.measure.count = count
    if rangev ~= 0 then
      SMU.measure.autorangev =SMU.AUTORANGE_OFF
      SMU.measure.rangev = rangev
    else
      SMU.measure.autorangev = SMU.AUTORANGE_ON
    end
    SMU.measure.interval = 0.001
    mybuffer = SMU.makebuffer(count)
    SMU.measure.overlappedv(mybuffer)
    waitcomplete()

    print("VoltageStart:\r\n")
    printbuffer(1, count, mybuffer)
    mybuffer = nil
    print("VoltageEnd\r\n")
    print(frame_end_flag)
  end

  function measure_current(rangei,NPLC)
    local SMU = smux
    SMU.measure.nplc = NPLC
    if rangei ~= 0 then
      SMU.measure.autorangei = SMU.AUTORANGE_OFF
      SMU.measure.rangei = rangei    -- Required for 5V pulse amplitude
    else
      SMU.measure.autorangei = SMU.AUTORANGE_ON
    end
    format.data = format.ASCII
    print("CurrentStart:\r\n")
    print(SMU.measure.i())
    print("CurrentEnd\r\n")
    print(frame_end_flag)
  end

  function measure_current_mult(count,rangei,NPLC)
    print("measure_current_mult count,rangei: ", count,rangei)

    local SMU = smux
    format.data = format.ASCII
    SMU.measure.nplc = NPLC
    SMU.measure.count = count
    if rangei ~= 0 then
      SMU.measure.autorangei = SMU.AUTORANGE_OFF
      SMU.measure.rangei = rangei    -- Required for 5V pulse amplitude
    else
      SMU.measure.autorangei = SMU.AUTORANGE_ON
    end
    SMU.measure.interval = 0.001
    mybuffer = SMU.makebuffer(count)
    SMU.measure.overlappedi(mybuffer)
    waitcomplete()

    print("CurrentStart:\r\n")
    printbuffer(1, count, mybuffer)
    mybuffer = nil
    print("CurrentEnd\r\n")
    print(frame_end_flag)
  end

  function output_volt(levelv,limiti,senseMode,rangev,enable_highc)
    local SMU=smux
    SMU.source.output = SMU.OUTPUT_OFF
    if levelv ~= 0 then
        SMU.source.func = SMU.OUTPUT_DCVOLTS

        if rangev ~= 0 then
          SMU.source.rangev = rangev
        else
          SMU.source.autorangev = SMU.AUTORANGE_ON
        end

        if enable_highc and enable_highc == 1 then
          SMU.source.highc = SMU.ENABLE
        else
          SMU.source.highc = SMU.DISABLE
        end

        SMU.source.limiti = limiti
        SMU.source.levelv=levelv
        if senseMode == 2 then
          SMU.sense = SMU.SENSE_LOCAL
        else
          SMU.sense = SMU.SENSE_REMOTE
        end
        SMU.source.output= SMU.OUTPUT_ON
    end
    -- print(frame_end_flag)
  end

  function output_curr(leveli,limitv,senseMode,rangei,enable_highc)
    local SMU=smux
    SMU.source.output = SMU.OUTPUT_OFF
    if leveli ~= 0 then
        SMU.source.func = SMU.OUTPUT_DCAMPS

        if rangei ~= 0 then
          SMU.source.rangei = rangei
        else
          SMU.source.autorangei = SMU.AUTORANGE_ON
        end

        if enable_highc and enable_highc == 1 then
          SMU.source.highc = SMU.ENABLE
        else
          SMU.source.highc = SMU.DISABLE
        end

        SMU.source.limitv = limitv
        SMU.source.leveli = leveli
        if senseMode == 2 then
          SMU.sense = SMU.SENSE_LOCAL
        else
          SMU.sense = SMU.SENSE_REMOTE
        end
        -- SMU.source.autorangev = SMU.AUTORANGE_ON
        SMU.source.output = SMU.OUTPUT_ON
    end

    -- print(frame_end_flag)
  end

  function measure_resistance(rangev,rangei,NPLC)
    local SMU = smux
    SMU.measure.nplc = NPLC

    if rangev ~= 0 then
      SMU.measure.autorangev =SMU.AUTORANGE_OFF
      SMU.measure.rangev = rangev
    else
      SMU.measure.autorangev = SMU.AUTORANGE_ON
    end

    if rangei ~= 0 then
      SMU.measure.autorangei = SMU.AUTORANGE_OFF
      SMU.measure.rangei = rangei    -- Required for 5V pulse amplitude
    else
      SMU.measure.autorangei = SMU.AUTORANGE_ON
    end

    format.data = format.ASCII
    print("ResistanceStart:\r\n")
    print(SMU.measure.r())
    print("ResistanceEnd\r\n")
    print(frame_end_flag)
  end

  function measure_resistance_mult(count,rangev,rangei,NPLC)
    print("measure_resistance_mult count,rangev,rangei,NPLC: ", count,rangev,rangei,NPLC)

    local SMU = smux
    format.data = format.ASCII
    SMU.measure.nplc = NPLC
    SMU.measure.count = count

    if rangev ~= 0 then
      SMU.measure.autorangev =SMU.AUTORANGE_OFF
      SMU.measure.rangev = rangev
    else
      SMU.measure.autorangev = SMU.AUTORANGE_ON
    end

    if rangei ~= 0 then
      SMU.measure.autorangei = SMU.AUTORANGE_OFF
      SMU.measure.rangei = rangei    -- Required for 5V pulse amplitude
    else
      SMU.measure.autorangei = SMU.AUTORANGE_ON
    end
    SMU.measure.interval = 0.001
    mybuffer = SMU.makebuffer(count)
    SMU.measure.overlappedr(mybuffer)
    waitcomplete()

    print("ResistanceStart:\r\n")
    printbuffer(1, count, mybuffer)
    mybuffer = nil
    print("ResistanceEnd\r\n")
    print(frame_end_flag)
  end

--sample : 
--P2 : pulse_current_N(10,0.0036,30,1,0.001,0.001,330,0.0005,1,1,1,10,1)
--P3 : pulse_current_N(10,0.0075,5,0.3,0.001,0.001,330,0.0005,1,1,1,10,1)
--IA916  : pulse_current_N(10,0.009,5,0.3,0.001,0.001,330,0.0005,1,1,1,10,1)
--IA8618 : pulse_current_N(10,0.0025,5,1.754,0.001,0.001,330,0.0005,1,1,1,10,1)
function pulse_current_N(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,print_raw_data,num_of_measure_pulses,enable_power_meter_trigger,enable_timely_dio_out,enable_dio_out_7510_per_pulse,enable_highc)
      local SMU=smux
      local pulse_period = 1/pulse_freq
      local pulse_width = pulse_width
      local num_of_pulses = num_of_pulses
      local iv_flag =1 --0=V,1=I
      local meas_range_v=4
      local meas_range_i=0.1
      local leveli=pulse_on_level
      local limitv=4
      local levelv=0
      local limiti = 0.001
      local pulse_delay = 300e-6
      local trig_out_pulse_start_line_1 = 1
      local trig_out_pulse_start_line_2 = 2
      local trig_out_pulse_start_line_3 = 3
      local trig_out_pulse_start_delay = 1e-8
      local trig_out_pulse_start_PW = 1e-3
      
      local trig_out_per_pulse_line_1 = 4
      local trig_out_per_pulse_line_2 = 5
      local trig_out_per_pulse_line_3 = 6
      local trig_out_per_pulse_delay = 1e-8
      local trig_out_per_pulse_PW = 155e-6

     -- local enable_timely_dio_out = 1
      local timely_dio_out_line = 7
      local timely_dio_out_PW = 80e-6
      local timely_dio_out_delay = 100e-3
      local timely_dio_out_cnt = 10
      
    -- local enable_dio_out_7510_per_pulse = 1
      local dio_out_7510_line = 8
      local dio_out_7510_PW = 80e-6

      local trig_out_power_meter_line_9 = 9
      local trig_out_power_meter_PW = 1e-3

      pulse_reading_cnt = math.ceil(pulse_width/pulse_all_meas_interval) + 2--pulse_all_meas_pts
      
      if num_of_measure_pulses and num_of_pulses > num_of_measure_pulses then
        real_measure_pulses_number = num_of_measure_pulses;
      else
        real_measure_pulses_number = num_of_pulses;
      end

      local reading_cnt = pulse_reading_cnt * real_measure_pulses_number;
     -- local buf_cap =math.floor(60000/reading_cnt) *reading_cnt
      --local buf_cap = pulse_reading_cnt
      reset()
      
      SMU.nvbuffer1.clear()
      SMU.nvbuffer1.fillmode = SMU.FILL_WINDOW
      SMU.nvbuffer1.fillcount = reading_cnt
      SMU.nvbuffer1.appendmode = 1
      SMU.nvbuffer1.collecttimestamps = 1
      SMU.nvbuffer2.clear()
      SMU.nvbuffer2.fillmode = SMU.FILL_WINDOW
      SMU.nvbuffer2.fillcount = reading_cnt
      SMU.nvbuffer2.appendmode = 1
      SMU.nvbuffer2.collecttimestamps = 1

      SMU.source.autorangev = SMU.AUTORANGE_OFF 
      SMU.source.autorangei = SMU.AUTORANGE_OFF 
      SMU.measure.autorangei =SMU.AUTORANGE_OFF 
      SMU.measure.autorangev =SMU.AUTORANGE_OFF 
      SMU.measure.autozero = SMU.AUTOZERO_OFF
      SMU.sense = SMU.SENSE_REMOTE
      SMU.measure.rangev=meas_range_v
    -- SMU.measure.rangei=meas_range_i
      SMU.source.levelv = 0
      SMU.source.leveli = 0
      
      if iv_flag==0 then
          SMU.source.rangev = levelv    -- Required for 5V pulse amplitude
          SMU.source.limiti = limiti -- Idle compliance limit
      else
          SMU.source.rangei = leveli    -- Required  pulse amplitude
          SMU.source.limitv = limitv
      end

      PERIOD = trigger.timer[1]
      PERIOD.delay = pulse_period     
      PERIOD.stimulus = SMU.trigger.ARMED_EVENT_ID
      if num_of_pulses > 1 then
        PERIOD.count = num_of_pulses - 1
      elseif num_of_pulses == 0 then
        PERIOD.count = 0
      else
        PERIOD.count = 1
      end
      PERIOD.passthrough = true

    PULSE_WIDTH = trigger.timer[2]
    PULSE_WIDTH.delay = pulse_width + pulse_delay
    if num_of_pulses == 1 then
        PULSE_WIDTH.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
        PULSE_WIDTH.stimulus = PERIOD.EVENT_ID
    end
    PULSE_WIDTH.count = 1
    PULSE_WIDTH.passthrough = false
            
    PULSE_DELAY = trigger.timer[3]
    PULSE_DELAY.delay = pulse_delay
    if num_of_pulses == 1 then    
        PULSE_DELAY.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
        PULSE_DELAY.stimulus = PERIOD.EVENT_ID
    end
    PULSE_DELAY.count = 1
    PULSE_DELAY.passthrough = false
    
    TOTAL_START_DELAY = trigger.timer[4]
    TOTAL_START_DELAY.delay = 1e-9
    TOTAL_START_DELAY.stimulus = SMU.trigger.ARMED_EVENT_ID
    TOTAL_START_DELAY.count = 1
    TOTAL_START_DELAY.passthrough = false
    
    DIO_PULSE_START_DELAY_TIMER = trigger.timer[8]
    DIO_PULSE_START_DELAY_TIMER.delay = trig_out_pulse_start_delay
    DIO_PULSE_START_DELAY_TIMER.stimulus = TOTAL_START_DELAY.EVENT_ID
    DIO_PULSE_START_DELAY_TIMER.count = 1
    DIO_PULSE_START_DELAY_TIMER.passthrough = false
    
    DIO_PER_PULSEE_DELAY_TIMER = trigger.timer[7]
    DIO_PER_PULSEE_DELAY_TIMER.delay = trig_out_per_pulse_delay
    if num_of_pulses == 1 then
      DIO_PER_PULSEE_DELAY_TIMER.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
      DIO_PER_PULSEE_DELAY_TIMER.stimulus = PERIOD.EVENT_ID
    end

    DIO_PER_PULSEE_DELAY_TIMER.count = 1
    DIO_PER_PULSEE_DELAY_TIMER.passthrough = false
    
    TIMELY_DIO_OUT_TIMER = trigger.timer[6]
    TIMELY_DIO_OUT_TIMER.delay = timely_dio_out_delay
    TIMELY_DIO_OUT_TIMER.stimulus = TOTAL_START_DELAY.EVENT_ID
    TIMELY_DIO_OUT_TIMER.count = timely_dio_out_cnt
    TIMELY_DIO_OUT_TIMER.passthrough = false
   
    if enable_trig_out_pulse_start ==1 then
        digio.writebit(trig_out_pulse_start_line_1, 1)
        digio.trigger[trig_out_pulse_start_line_1].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_1].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_1].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_pulse_start_line_2, 1)
        digio.trigger[trig_out_pulse_start_line_2].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_2].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_2].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_pulse_start_line_3, 1)
        digio.trigger[trig_out_pulse_start_line_3].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_3].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_3].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
    end
    
    if enable_trig_out_per_pulse ==1 then
        digio.writebit(trig_out_per_pulse_line_1, 1)
        digio.trigger[trig_out_per_pulse_line_1].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_1].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_1].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_per_pulse_line_2, 1)
        digio.trigger[trig_out_per_pulse_line_2].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_2].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_2].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_per_pulse_line_3, 1)
        digio.trigger[trig_out_per_pulse_line_3].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_3].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_3].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
    end


    if enable_dio_out_7510_per_pulse == 1 then
        digio.writebit(dio_out_7510_line, 1)
        digio.trigger[dio_out_7510_line].mode = digio.TRIG_FALLING
        digio.trigger[dio_out_7510_line].pulsewidth = dio_out_7510_PW
        if num_of_pulses == 1 then    
            digio.trigger[dio_out_7510_line].stimulus = SMU.trigger.ARMED_EVENT_ID
        else
            digio.trigger[dio_out_7510_line].stimulus = PERIOD.EVENT_ID
        end
    end
  
    if enable_timely_dio_out == 1 then
        digio.writebit(timely_dio_out_line, 1)
        digio.trigger[timely_dio_out_line].mode = digio.TRIG_FALLING
        digio.trigger[timely_dio_out_line].pulsewidth = timely_dio_out_PW
        digio.trigger[timely_dio_out_line].stimulus = TIMELY_DIO_OUT_TIMER.EVENT_ID
    end

    if enable_power_meter_trigger == 1 then
        digio.writebit(trig_out_power_meter_line_9, 1)
        digio.trigger[trig_out_power_meter_line_9].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_power_meter_line_9].pulsewidth = trig_out_power_meter_PW
        digio.trigger[trig_out_power_meter_line_9].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
    end
    
    SMU.trigger.arm.count = 1      -- Default
    SMU.trigger.arm.stimulus = 0   -- Default; like SCPI IMMediate
    SMU.trigger.count = num_of_pulses  -- Matches number of pulses in this case
    -- Configure Source Event Detector and Source Action Block
    SMU.trigger.source.stimulus = PULSE_DELAY.EVENT_ID
    SMU.trigger.source.action = SMU.ENABLE
    if iv_flag==0 then
        SMU.trigger.source.listv({levelv})                  -- Could also use linearv(5,5,5)
        SMU.trigger.source.limiti = limiti--smua.LIMIT_AUTO    -- Default; use Idle State limit
    else
        SMU.trigger.source.listi({leveli})                  -- Could also use linearv(5,5,5)
        SMU.trigger.source.limitv = limitv ---smua.LIMIT_AUTO    -- Default; use Idle State limit
    end
    
    -- Configure Measure Event Detector and Measure Action Block 
    SMU.measure.nplc = NPLC--20us
    --SMU.trigger.measure.stimulus = PULSE_DELAY.EVENT_ID       -- Default; like SCPI IMMediateh
    
    if num_of_pulses == 1 then
        SMU.trigger.measure.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
        SMU.trigger.measure.stimulus = PERIOD.EVENT_ID
    end

    SMU.trigger.measure.action = SMU.ASYNC
    SMU.measure.delay= pulse_all_meas_delay
    SMU.measure.count = pulse_reading_cnt
    SMU.measure.interval =pulse_all_meas_interval--0.001
    SMU.trigger.measure.iv(SMU.nvbuffer1,SMU.nvbuffer2)  
    -- Configure End Pulse Event Detector and End Pulse Action Block    
    SMU.trigger.endpulse.stimulus = PULSE_WIDTH.EVENT_ID
    SMU.trigger.endpulse.action = SMU.SOURCE_IDLE
    -- SOURCE_IDLE for pulse or SOURCE_HOLD for staircase
    -- Configure End Sweep Action Block
    SMU.trigger.endsweep.action = SMU.SOURCE_IDLE
    --Stay at last set level (SOURCE_HOLD) or go to idle level (SOURCE_IDLE)   
    if enable_highc and enable_highc == 1 then
      SMU.source.highc = SMU.ENABLE
    else
      SMU.source.highc = SMU.DISABLE
    end
    SMU.source.output = SMU.OUTPUT_ON -- Must turn on output
    SMU.trigger.initiate() -- Initiate Trigger Model Operation

      ind = 1
      pulse_valid_number = math.ceil((pulse_width+pulse_delay - pulse_all_meas_delay)/pulse_all_meas_interval) - trim_pulse_number - trim_pulse_number;

      while true do
          if SMU.nvbuffer1.n >=ind*reading_cnt then
              start_t = SMU.nvbuffer1.timestamps[(ind-1)*reading_cnt+1]              
              end_t= SMU.nvbuffer1.timestamps[ind*reading_cnt]
              true_end  = start_t+pulse_period*10
              local CurrPulseStr="";
              local VoltPulseStr="";
              local __volt=0;
              local __curr=0;
              for i=1,real_measure_pulses_number do
                -- print(i)
                local start_index = (i-1)*pulse_reading_cnt + 1 + trim_pulse_number;
                local onepulseVolt = 0;
                local onepulseCurr = 0;
                for j=start_index,start_index+pulse_valid_number-1 do
                  -- print(j)
                  onepulseVolt = onepulseVolt + SMU.nvbuffer2.readings[j];
                  onepulseCurr = onepulseCurr + SMU.nvbuffer1.readings[j];
                  __volt = __volt + SMU.nvbuffer2.readings[j];
                  __curr = __curr + SMU.nvbuffer1.readings[j];
                end

                if i == real_measure_pulses_number then
                  VoltPulseStr = VoltPulseStr..tostring(onepulseVolt/pulse_valid_number);
                  CurrPulseStr = CurrPulseStr..tostring(onepulseCurr/pulse_valid_number);
                else
                  VoltPulseStr = VoltPulseStr..tostring(onepulseVolt/pulse_valid_number)..",";
                  CurrPulseStr = CurrPulseStr..tostring(onepulseCurr/pulse_valid_number)..",";
                end
              end
              
              if real_measure_pulses_number > 0 and pulse_valid_number > 0 then
                __volt = __volt/(real_measure_pulses_number*pulse_valid_number)
                __curr = __curr/(real_measure_pulses_number*pulse_valid_number)
              end 
              
              print("Current:\r\n")
              print(__curr);
              print("Voltage:\r\n")              
              print(__volt);              
              print("Time:\r\n")
              print("0.000000");

              print("CurrentPeaks:\r\n");
              print(CurrPulseStr)
              print("VoltPeaks:\r\n");
              print(VoltPulseStr)
              print("PeaksEnd:\r\n");
                
              -- if ind ==buf_cap/reading_cnt then
              --     ind = 1
              -- else
              --     ind = ind+1
              -- end
              
              if print_raw_data ~= 0 then
                print("Current_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer1.readings)
                print("Voltage_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer2.readings)              
                print("Time_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer1.timestamps)
                print("RAW_DATA_END\r\n")
              end

              break;
          end
          delay(0.05)
      end      

      print("Done!");
      waitcomplete()  -- Trigger Model Operation is an overlapped process
                      -- Allows monitoring of Reading Buffers and Status System
      SMU.source.output = SMU.OUTPUT_OFF

      ---- ADDED 0928 ----
      for i = 1,6 do
          if SMU.source.output == SMU.OUTPUT_OFF then
              print("SMU_OFF")
              break;
          else
              delay(0.5)
          end
      end

      if SMU.source.output ~= SMU.OUTPUT_OFF then
          print("SMU_TIMEOUT")
      end
      print(frame_end_flag)
  end


function SetSMUHighResOffMode()
  -- body
  local SMU=smux
  SMU.source.offmode = SMU.output_High_Z
  print(frame_end_flag)
end

global_reading_cnt = 80
function pulse_setup(num_of_pulses, pulse_width, pulse_freq, pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,enable_timely_dio_out,enable_dio_out_7510_per_pulse,num_of_measure_pulses,enable_power_meter_trigger,enable_highc)
    local SMU=smux
    local pulse_period = 1/pulse_freq
    local pulse_width = pulse_width
    local num_of_pulses = num_of_pulses
    local iv_flag =1 --0=V,1=I
    local meas_range_v=4
    local meas_range_i=0.2
    local leveli=pulse_on_level
    local limitv=4
    local levelv=0
    local limiti = 0.001
    local pulse_delay = 300e-6
    local trig_out_pulse_start_line_1 = 1
    local trig_out_pulse_start_line_2 = 2
    local trig_out_pulse_start_line_3 = 3
    local trig_out_pulse_start_delay = 1e-8
    local trig_out_pulse_start_PW = 1e-3
    
    local trig_out_per_pulse_line_1 = 4
    local trig_out_per_pulse_line_2 = 5
    local trig_out_per_pulse_line_3 = 6
    local trig_out_per_pulse_delay = 1e-8
    local trig_out_per_pulse_PW = 155e-6
    
    -- local enable_timely_dio_out = 1
    local timely_dio_out_line = 7
    local timely_dio_out_PW = 80e-6
    local timely_dio_out_delay = 100e-3
    local timely_dio_out_cnt = 10
    
    -- local enable_dio_out_7510_per_pulse = 1
    local dio_out_7510_line = 8
    local dio_out_7510_PW = 80e-6

    local trig_out_power_meter_line_9 = 9
    local trig_out_power_meter_PW = 1e-3

    -- local reading_cnt = pulse_all_meas_pts
    -- local buf_cap =math.floor(60000/reading_cnt) *reading_cnt
    pulse_reading_cnt = math.ceil(pulse_width/pulse_all_meas_interval) + 2--pulse_all_meas_pts
      
    if num_of_measure_pulses and num_of_pulses > num_of_measure_pulses then
      real_measure_pulses_number = num_of_measure_pulses;
    else
      real_measure_pulses_number = num_of_pulses;
    end

    local reading_cnt = pulse_reading_cnt * real_measure_pulses_number;
    global_reading_cnt = reading_cnt;
    -- local buf_cap = reading_cnt
    reset()

    SMU.nvbuffer1.clear()
    SMU.nvbuffer1.fillmode = SMU.FILL_WINDOW
    SMU.nvbuffer1.fillcount = reading_cnt
    SMU.nvbuffer1.appendmode = 1
    SMU.nvbuffer1.collecttimestamps = 1
    SMU.nvbuffer2.clear()
    SMU.nvbuffer2.fillmode = SMU.FILL_WINDOW
    SMU.nvbuffer2.fillcount = reading_cnt
    SMU.nvbuffer2.appendmode = 1
    SMU.nvbuffer2.collecttimestamps = 1

    SMU.source.autorangev = SMU.AUTORANGE_OFF 
    SMU.source.autorangei = SMU.AUTORANGE_OFF 
    SMU.measure.autorangei =SMU.AUTORANGE_OFF 
    SMU.measure.autorangev =SMU.AUTORANGE_OFF 
    SMU.measure.autozero = SMU.AUTOZERO_OFF
    SMU.sense = SMU.SENSE_REMOTE
    SMU.measure.rangev=meas_range_v
    SMU.source.levelv = 0
    SMU.source.leveli = 0
    
    if iv_flag==0 then
        SMU.source.rangev = levelv    -- Required for 5V pulse amplitude
        SMU.source.limiti = limiti -- Idle compliance limit
    else
        SMU.source.rangei = leveli    -- Required  pulse amplitude
        SMU.source.limitv = limitv
    end

    if enable_highc and enable_highc == 1 then
      SMU.source.highc = SMU.ENABLE
    else
      SMU.source.highc = SMU.DISABLE
    end

    PERIOD = trigger.timer[1]
    PERIOD.delay = pulse_period     
    PERIOD.stimulus = SMU.trigger.ARMED_EVENT_ID
    if num_of_pulses > 1 then
      PERIOD.count = num_of_pulses - 1
    elseif num_of_pulses == 0 then
      PERIOD.count = 0
    else
      PERIOD.count = 1
    end
    PERIOD.passthrough = true

    PULSE_WIDTH = trigger.timer[2]
    PULSE_WIDTH.delay = pulse_width + pulse_delay
    if num_of_pulses == 1 then
        PULSE_WIDTH.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
        PULSE_WIDTH.stimulus = PERIOD.EVENT_ID
    end
    PULSE_WIDTH.count = 1
    PULSE_WIDTH.passthrough = false
            
    PULSE_DELAY = trigger.timer[3]
    PULSE_DELAY.delay = pulse_delay
    if num_of_pulses == 1 then    
        PULSE_DELAY.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
        PULSE_DELAY.stimulus = PERIOD.EVENT_ID
    end
    PULSE_DELAY.count = 1
    PULSE_DELAY.passthrough = false
    
    
    TOTAL_START_DELAY = trigger.timer[4]
    TOTAL_START_DELAY.delay = 1e-9
    TOTAL_START_DELAY.stimulus = SMU.trigger.ARMED_EVENT_ID
    TOTAL_START_DELAY.count = 1
    TOTAL_START_DELAY.passthrough = false
    
    DIO_PULSE_START_DELAY_TIMER = trigger.timer[8]
    DIO_PULSE_START_DELAY_TIMER.delay = trig_out_pulse_start_delay
    DIO_PULSE_START_DELAY_TIMER.stimulus = TOTAL_START_DELAY.EVENT_ID
    DIO_PULSE_START_DELAY_TIMER.count = 1
    DIO_PULSE_START_DELAY_TIMER.passthrough = false
    
    DIO_PER_PULSEE_DELAY_TIMER = trigger.timer[7]
    DIO_PER_PULSEE_DELAY_TIMER.delay = trig_out_per_pulse_delay
    -- DIO_PER_PULSEE_DELAY_TIMER.stimulus = PERIOD.EVENT_ID
    if num_of_pulses == 1 then
      DIO_PER_PULSEE_DELAY_TIMER.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
      DIO_PER_PULSEE_DELAY_TIMER.stimulus = PERIOD.EVENT_ID
    end
    DIO_PER_PULSEE_DELAY_TIMER.count = 1
    DIO_PER_PULSEE_DELAY_TIMER.passthrough = false
    
    TIMELY_DIO_OUT_TIMER = trigger.timer[6]
    TIMELY_DIO_OUT_TIMER.delay = timely_dio_out_delay
    TIMELY_DIO_OUT_TIMER.stimulus = TOTAL_START_DELAY.EVENT_ID
    TIMELY_DIO_OUT_TIMER.count = timely_dio_out_cnt
    TIMELY_DIO_OUT_TIMER.passthrough = false
    
    -- enable_trig_out_pulse_start = 1
    -- enable_trig_out_per_pulse = 1
    -- enable_timely_dio_out = 0 

    if enable_trig_out_pulse_start ==1 then
        digio.writebit(trig_out_pulse_start_line_1, 1)
        digio.trigger[trig_out_pulse_start_line_1].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_1].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_1].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_pulse_start_line_2, 1)
        digio.trigger[trig_out_pulse_start_line_2].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_2].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_2].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_pulse_start_line_3, 1)
        digio.trigger[trig_out_pulse_start_line_3].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_pulse_start_line_3].pulsewidth = trig_out_pulse_start_PW
        digio.trigger[trig_out_pulse_start_line_3].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
    end
    
    if enable_trig_out_per_pulse ==1 then
        digio.writebit(trig_out_per_pulse_line_1, 1)
        digio.trigger[trig_out_per_pulse_line_1].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_1].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_1].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_per_pulse_line_2, 1)
        digio.trigger[trig_out_per_pulse_line_2].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_2].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_2].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
        
        digio.writebit(trig_out_per_pulse_line_3, 1)
        digio.trigger[trig_out_per_pulse_line_3].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_per_pulse_line_3].pulsewidth = trig_out_per_pulse_PW
        digio.trigger[trig_out_per_pulse_line_3].stimulus = DIO_PER_PULSEE_DELAY_TIMER.EVENT_ID
    end

    if enable_dio_out_7510_per_pulse == 1 then
        digio.writebit(dio_out_7510_line, 1)
        digio.trigger[dio_out_7510_line].mode = digio.TRIG_FALLING
        digio.trigger[dio_out_7510_line].pulsewidth = dio_out_7510_PW
        if num_of_pulses == 1 then    
            digio.trigger[dio_out_7510_line].stimulus = SMU.trigger.ARMED_EVENT_ID
        else
            digio.trigger[dio_out_7510_line].stimulus = PERIOD.EVENT_ID
        end
    end
    
    if enable_timely_dio_out == 1 then
        --TIMELY_DIO_OUT_TIMER = trigger.timer[5]
        --TIMELY_DIO_OUT_TIMER.delay = timely_dio_out_delay
        --TIMELY_DIO_OUT_TIMER.stimulus = SMU.trigger.ARMED_EVENT_ID
        --TIMELY_DIO_OUT_TIMER.count = timely_dio_out_cnt
        --TIMELY_DIO_OUT_TIMER.passthrough = true

        digio.writebit(timely_dio_out_line, 1)
        digio.trigger[timely_dio_out_line].mode = digio.TRIG_FALLING
        digio.trigger[timely_dio_out_line].pulsewidth = timely_dio_out_PW
        digio.trigger[timely_dio_out_line].stimulus = TIMELY_DIO_OUT_TIMER.EVENT_ID
    end    

    if enable_power_meter_trigger == 1 then
        digio.writebit(trig_out_power_meter_line_9, 1)
        digio.trigger[trig_out_power_meter_line_9].mode = digio.TRIG_FALLING
        digio.trigger[trig_out_power_meter_line_9].pulsewidth = trig_out_power_meter_PW
        digio.trigger[trig_out_power_meter_line_9].stimulus = DIO_PULSE_START_DELAY_TIMER.EVENT_ID
    end
    
    SMU.trigger.arm.count = 1      -- Default
    SMU.trigger.arm.stimulus = 0   -- Default; like SCPI IMMediate
    SMU.trigger.count = num_of_pulses  -- Matches number of pulses in this case
    -- Configure Source Event Detector and Source Action Block 

    SMU.trigger.source.stimulus = PULSE_DELAY.EVENT_ID
    SMU.trigger.source.action = SMU.ENABLE
    if iv_flag==0 then
        SMU.trigger.source.listv({levelv})                  -- Could also use linearv(5,5,5)
        SMU.trigger.source.limiti = limiti--smua.LIMIT_AUTO    -- Default; use Idle State limit
    else
        SMU.trigger.source.listi({leveli})                  -- Could also use linearv(5,5,5)
        SMU.trigger.source.limitv = limitv ---smua.LIMIT_AUTO    -- Default; use Idle State limit
    end
    
    -- Configure Measure Event Detector and Measure Action Block 
    SMU.measure.nplc = NPLC--20us
    --SMU.trigger.measure.stimulus = PULSE_DELAY.EVENT_ID       -- Default; like SCPI IMMediateh
    if num_of_pulses == 1 then
      SMU.trigger.measure.stimulus = SMU.trigger.ARMED_EVENT_ID
    else
      SMU.trigger.measure.stimulus = PERIOD.EVENT_ID
    end

    SMU.trigger.measure.action = SMU.ASYNC
    SMU.measure.delay= pulse_all_meas_delay
    SMU.measure.count = pulse_reading_cnt
    SMU.measure.interval =pulse_all_meas_interval--0.001
    SMU.trigger.measure.iv(SMU.nvbuffer1,SMU.nvbuffer2)  
    -- Configure End Pulse Event Detector and End Pulse Action Block    
    SMU.trigger.endpulse.stimulus = PULSE_WIDTH.EVENT_ID
    SMU.trigger.endpulse.action = SMU.SOURCE_IDLE
    -- SOURCE_IDLE for pulse or SOURCE_HOLD for staircase
    -- Configure End Sweep Action Block
    SMU.trigger.endsweep.action = SMU.SOURCE_IDLE
    --Stay at last set level (SOURCE_HOLD) or go to idle level (SOURCE_IDLE)   
    pulse_valid_number = math.ceil((pulse_width+pulse_delay - pulse_all_meas_delay)/pulse_all_meas_interval) - trim_pulse_number - trim_pulse_number;
  end

  function pulse_trigger(print_raw_data)
      local SMU=smux
      local reading_cnt = global_reading_cnt;
      -- local buf_cap =math.floor(60000/reading_cnt) *reading_cnt
      
      SMU.nvbuffer1.clear()
      SMU.nvbuffer2.clear()
      SMU.source.output = SMU.OUTPUT_ON -- Must turn on output
      SMU.trigger.initiate() -- Initiate Trigger Model Operation
      ind = 1
      while true do
          if SMU.nvbuffer1.n >=ind*reading_cnt then            
              
              local CurrPulseStr="";
              local VoltPulseStr="";
              local __volt=0;
              local __curr=0;
              for i=1,real_measure_pulses_number do
                -- print(i)
                local start_index = (i-1)*pulse_reading_cnt + 1 + trim_pulse_number;
                local onepulseVolt = 0;
                local onepulseCurr = 0;
                for j=start_index,start_index+pulse_valid_number-1 do
                  -- print(j)
                  onepulseVolt = onepulseVolt + SMU.nvbuffer2.readings[j];
                  onepulseCurr = onepulseCurr + SMU.nvbuffer1.readings[j];
                  __volt = __volt + SMU.nvbuffer2.readings[j];
                  __curr = __curr + SMU.nvbuffer1.readings[j];
                end

                if i == real_measure_pulses_number then
                  VoltPulseStr = VoltPulseStr..tostring(onepulseVolt/pulse_valid_number);
                  CurrPulseStr = CurrPulseStr..tostring(onepulseCurr/pulse_valid_number);
                else
                  VoltPulseStr = VoltPulseStr..tostring(onepulseVolt/pulse_valid_number)..",";
                  CurrPulseStr = CurrPulseStr..tostring(onepulseCurr/pulse_valid_number)..",";
                end
              end
              
              if real_measure_pulses_number > 0 and pulse_valid_number > 0 then
                __volt = __volt/(real_measure_pulses_number*pulse_valid_number)
                __curr = __curr/(real_measure_pulses_number*pulse_valid_number)
              end 
              
              print("Current:\r\n")
              print(__curr);
              print("Voltage:\r\n")              
              print(__volt);              
              print("Time:\r\n")
              print("0.000000");
                
              print("CurrentPeaks:\r\n");
              print(CurrPulseStr)
              print("VoltPeaks:\r\n");
              print(VoltPulseStr)
              print("PeaksEnd:\r\n");

              -- if ind ==buf_cap/reading_cnt then
              --     ind = 1
              -- else
              --     ind = ind+1
              -- end

              if print_raw_data ~= 0 then
                print("Current_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer1.readings)
                print("Voltage_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer2.readings)              
                print("Time_RAW_DATA:\r\n")
                printbuffer(1,reading_cnt, SMU.nvbuffer1.timestamps)
                print("RAW_DATA_END\r\n")
              end

              break;
          end
          delay(0.05)
      end      

      print("Done!");
      waitcomplete()  -- Trigger Model Operation is an overlapped process
                      -- Allows monitoring of Reading Buffers and Status System
      SMU.source.output = SMU.OUTPUT_OFF

      ---- ADDED 0928 ----
      for i = 1,6 do
          if SMU.source.output == SMU.OUTPUT_OFF then
              print("SMU_OFF")
              break;
          else
              delay(0.5)
          end
      end

      if SMU.source.output ~= SMU.OUTPUT_OFF then
          print("SMU_TIMEOUT")
      end
      print(frame_end_flag)

  end

  endscript
  pulseinterface.save()
  pulseinterface.run()
]]

local present_tsp_string = original_tsp_string;

local function UpdateRawDataBuffer(voltageBuffer,currentBuffer,timeBuffer)
  if voltageBuffer then
    voltage_raw_buffer = nil;
    voltage_raw_buffer = string.gsub(voltageBuffer,"\r","");
    voltage_raw_buffer = string.gsub(voltage_raw_buffer,"\n","");
    voltage_raw_buffer = string.gsub(voltage_raw_buffer," ","");
  end

  if currentBuffer then
    current_raw_buffer = nil;
    current_raw_buffer = string.gsub(currentBuffer,"\r","");
    current_raw_buffer = string.gsub(current_raw_buffer,"\n","");
    current_raw_buffer = string.gsub(current_raw_buffer," ","");
  end

  if timeBuffer then
    timestamp_raw_buffer = nil;
    timestamp_raw_buffer = string.gsub(timeBuffer,"\r","");
    timestamp_raw_buffer = string.gsub(timestamp_raw_buffer,"\n","");
    timestamp_raw_buffer = string.gsub(timestamp_raw_buffer," ","");
  end
  
end

--[[
function split(str, delimiter)
  if (delimiter=='') then return false end  
  local pos,arr = 0, {}  
  -- for each divider found  
  for st,sp in function() return string.find(str, delimiter, pos, true) end do  
    table.insert(arr, string.sub(str, pos, st - 1))  
    pos = sp + 1  
  end  
  table.insert(arr, string.sub(str, pos))  
  return arr  
end
]]

local function ReadFile(file_path)
  local ret = nil;
  local path = file_path;
  local f = io.open(path, "r");
  if f == nil then 
    return nil, "failed to open file at: "..path; 
  else
    ret = f:read("*all");
    f:close();
    return ret;
  end 
end

local function GetTSPFile()
  local filepath = CurrentDir().."/instrument/pulseinterface.tsp";
  print(CurrentDir())
  local tempString = ReadFile(filepath);
  -- local tempString = ReadFile("pulseinterface.tsp");
  if tempString ~= nil then
    -- if string.find(stationName,"C2") and string.find(stage,"PRE_VADER") then
    --   tempString = string.gsub(tempString,"pulse_delay%s*=%s*300e%-6","pulse_delay = 1e-3");
    -- end
    original_tsp_string = tempString;
    print("TSPFilePath:",original_tsp_string);
  end
end

local function AverageOfDataString(dataString)
  local value = -999; 
  local sum = 0;
  local index =0;

  for v in tostring(dataString):gmatch("([^,]+)") do
    v = tonumber(v);
    if  (v) then
      index = index +1;
      sum = sum + v;
    end
  end
  
  if index > 0 then
    value = sum / index;  
    print("AverageOfDataString :",value);
  else
    print("AverageOfDataString is -999 because of data length is 0");

  end
  
  return value;
end

function SMU_RS.SetHighCapMode(enable)
  -- body
  if enable == 1 then
    EnableHighCapMode = 1;
  else
    EnableHighCapMode = 0;
  end
  return true;
end

function SMU_RS.GetHighCapMode()
  -- body
  local isCapMode = 0;
  if EnableHighCapMode == 1 then
    isCapMode = 1;
  end

  EnableHighCapMode = 0;
  return isCapMode;
end

--SMU Ethernet DST port: 5030
--SMU Ethernet RAW-SOCKET port: 5025
--Connect SMU should open as below sequence:
--Connect DST port, then disconnect the DST port, this step will delete all the existed socket connection;
--Connect RAW-SOCKET port;
local SMU_DST_PORT = 5030;
local SMU_RAW_SOCKET_PORT = 5025;
function SMU_RS.Open()
  --[[
  local flag = false;
  port_setting = port_config;
  ethernet_smu.CreateTcpClient(port_config.name);
  ethernet_smu.OpenTcpClient(port_config.name,port_config.ip..":"..tostring(SMU_DST_PORT));
  time_utils.delay(100);
  ethernet_smu.CloseTcpClient(port_config.name);
  ethernet_smu.DeleteTcpClient(port_config.name);
  time_utils.delay(100);
  ethernet_smu.CreateTcpClient(port_config.name);
  flag = ethernet_smu.OpenTcpClient(port_config.name,port_config.ip..":"..tostring(SMU_RAW_SOCKET_PORT));
  connect_state = flag;
  --copy tsp script string from the tsp file;
  if flag == nil or flag == false then
    assert(false,"Open smu net Port fail");
  end
  --]]
  print("SMU_RS.Locker init")
  locker = InstrumentLocker()
  return locker:createInstrumentLocker(deviceName)
  --[[
  GetTSPFile();
  -- ethernet_smu.ClearBuffer(port_config.name);
  setDetectString(port_setting.name,frame_end_flag);
  writeString(port_config.name,original_tsp_string);
  return true;
  --]]
end

function SMU_RS.Close(port_config)
--   local flag = true;
--   ethernet_smu.CloseTcpClient(port_config.name);
--   ethernet_smu.DeleteTcpClient(port_config.name);
--   connect_state = false;
--   return flag;
  return locker:deleteInstrumentLocker()
end

function SMU_RS.QuerySate(sequence)
  setDetectString(port_setting.name,"\n");
  -- ethernet_smu.WaitForString(port_setting.name,400);
  -- local ret= ethernet_smu.ReadString(port_setting.name);
  -- print("QueryState ret:",ret);
  -- SMU_RS.Reset();
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,"*idn?\r\n",(sequence and sequence.timeout) or 500);
  setDetectString(port_setting.name,frame_end_flag);
  print("Smu Device Info: ",tostring(data));
  if data and #data > 0 then
    return true
  else
    return "--FAIL--SMU Disconnect,Please Check Hardware!";
  end
end

function SMU_RS.DCVOutput(voltage,limiti,senseMode,rangev)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  local vol = tonumber(voltage);
  if vol == nil then
    print("Parameter Error:voltage");
    return;
  end

  local limit_i = CONFIG.SMU_CURR_MAX;
  if limiti ~= nil and tonumber(limiti) then
    limit_i = tonumber(limiti)
  end

  local sense_Mode = 4;
  if senseMode and tonumber(senseMode) == 2 then
    sense_Mode = 2;
  end

  local range_v = 0;
  if rangev ~= nil and tonumber(rangev) then
    range_v = tonumber(rangev)
  end

  -- local cmd = "reset()\r\noutput_volt(levelv,limiti,senseMode,rangev,enable_highc)\r\n";
  local cmd = "output_volt(levelv,limiti,senseMode,rangev,enable_highc)\r\n";
  cmd = cmd:gsub("levelv",vol);
  cmd = cmd:gsub("limiti",limit_i);
  cmd = cmd:gsub("senseMode",sense_Mode);
  cmd = cmd:gsub("rangev",range_v);
  cmd = cmd:gsub("enable_highc",SMU_RS.GetHighCapMode());

  local timeOut = 2000;
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
  return true;
end

function SMU_RS.DCIOutput(current,limitv,senseMode,rangei)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  local curr = tonumber(current);
  if curr == nil then
    print("Parameter Error");
    return;
  end

  local limit_v = CONFIG.SMU_VOLT_MAX;
  if limitv ~= nil and tonumber(limitv) then
    limit_v = tonumber(limitv);
  end

  local sense_Mode = 4;
  if senseMode and tonumber(senseMode) == 2 then
    sense_Mode = 2;
  end

  local range_i = 0;
  if rangei ~= nil and tonumber(rangei) then
    range_i = tonumber(rangei);
  end

  -- local cmd = "reset()\r\noutput_curr(leveli,limitv,senseMode,rangei,enable_highc)\r\n";
  local cmd = "output_curr(leveli,limitv,senseMode,rangei,enable_highc)\r\n";
  cmd = cmd:gsub("leveli",curr);
  cmd = cmd:gsub("limitv",limit_v);
  cmd = cmd:gsub("senseMode",sense_Mode);
  cmd = cmd:gsub("rangei",range_i);
  cmd = cmd:gsub("enable_highc",SMU_RS.GetHighCapMode());

  local timeOut = 2000;
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
  return true;
end

function SMU_RS.MeasureV(rangev,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local voltage = 0;

  -- local cmd = [[
  --  smua.measure.nplc = 0.001
  --  format.data = format.ASCII
  --  print("VoltageStart:\r\n")
  --  print(smua.measure.v())
  --  print("VoltageEnd\r\n")
  -- ]]
  local range_v = 0;
  if rangev ~= nil and tonumber(rangev) then
    range_v = tonumber(rangev)
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_voltage(rangev,NPLC)\r\n";
  cmd = cmd:gsub("rangev",range_v);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,2000);
  print("Measure V Data: ", data);
  UpdateRawDataBuffer(data,nil,nil);
  local volt_str = tostring(data):match("VoltageStart:(.-)VoltageEnd");
  print("Voltage Capture : ",volt_str);
  -- local recvVoltage= tostring(data):match("([+-]?[%d%.]%d*%.?%d*[eE]?[+-]?%d*)") or -999;  
  voltage = AverageOfDataString(volt_str);
  locker:unlockInstrument()
  return voltage;
end

function SMU_RS.MeasureV_Mult(count,rangev,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local voltage = 0;
  local range_v = 0
  if rangev ~= nil and tonumber(rangev) then
    range_v = tonumber(rangev);
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_voltage_mult(COUNT,rangev,NPLC)\r\n";
  cmd = cmd:gsub("COUNT",count);
  cmd = cmd:gsub("rangev",range_v);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,2000);
  print("Measure V Data: ", data);
  UpdateRawDataBuffer(data,nil,nil);
  local volt_str = tostring(data):match("VoltageStart:\r\n(.-)VoltageEnd");
  print("Voltage Capture : ",volt_str);
  -- local recvCurrent= tostring(data):match("([+-]?[%d%.]%d*%.?%d*[eE]?[+-]?%d*)") or -999;
  voltage = AverageOfDataString(volt_str);
  locker:unlockInstrument()
  return voltage,volt_str;
end

function SMU_RS.MeasureI(rangei,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local current = 0;
  local range_i = 0
  if rangei ~= nil and tonumber(rangei) then
    range_i = tonumber(rangei)
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_current(rangei,NPLC)\r\n";
  cmd = cmd:gsub("rangei",range_i);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,2000);
  print("Measure I Data: ", data);
  UpdateRawDataBuffer(nil,data,nil);
  local curr_str = tostring(data):match("CurrentStart:(.-)CurrentEnd");
  print("Current Capture : ",curr_str);
  -- local recvCurrent= tostring(data):match("([+-]?[%d%.]%d*%.?%d*[eE]?[+-]?%d*)") or -999;
  current = AverageOfDataString(curr_str);
  locker:unlockInstrument()
  return current;
end

function SMU_RS.MeasureI_Mult(count,rangei,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local current = 0;
  local range_i = 0
  if rangei ~= nil and tonumber(rangei) then
    range_i = tonumber(rangei)
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_current_mult(COUNT,rangei,NPLC)\r\n";
  cmd = cmd:gsub("COUNT",count);
  cmd = cmd:gsub("rangei",range_i);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,5000);
  print("Measure I Data: ", data);
  UpdateRawDataBuffer(nil,data,nil);
  local curr_str = tostring(data):match("CurrentStart:\r\n(.-)CurrentEnd");
  print("Current Capture : ",curr_str);
  -- local recvCurrent= tostring(data):match("([+-]?[%d%.]%d*%.?%d*[eE]?[+-]?%d*)") or -999;
  current = AverageOfDataString(curr_str);
  locker:unlockInstrument()
  return current,curr_str;
end

function SMU_RS.MeasureR(rangev,rangei,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local resistance = 0;
  local range_v = 0;
  if rangev ~= nil and tonumber(rangev) then
    range_v = tonumber(rangev)
  end

  local range_i = 0
  if rangei ~= nil and tonumber(rangei) then
    range_i = tonumber(rangei)
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_resistance(rangev,rangei,NPLC)\r\n";
  cmd = cmd:gsub("rangev",range_v);
  cmd = cmd:gsub("rangei",range_i);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,2000);
  print("Measure R Data: ", data);
  local res_str = tostring(data):match("ResistanceStart:(.-)ResistanceEnd");
  print("Resistance Capture : ",res_str);
  resistance = AverageOfDataString(res_str);
  locker:unlockInstrument()
  return resistance;
end


function SMU_RS.MeasureR_Mult(count,rangev,rangei,NPLC)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end
  local resistance = 0;
  local range_v = 0;
  if rangev ~= nil and tonumber(rangev) then
    range_v = tonumber(rangev)
  end

  local range_i = 0
  if rangei ~= nil and tonumber(rangei) then
    range_i = tonumber(rangei)
  end

  local _NPLC = 0.1;
  if NPLC ~= nil and tonumber(NPLC) then
    _NPLC = tonumber(NPLC)
  end

  local cmd = "measure_resistance_mult(count,rangev,rangei,NPLC)\r\n";
  cmd = cmd:gsub("count",count);
  cmd = cmd:gsub("rangev",range_v);
  cmd = cmd:gsub("rangei",range_i);
  cmd = cmd:gsub("NPLC",_NPLC);
  setDetectString(port_setting.name,frame_end_flag);
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,5000);
  print("Measure R Data: ", data);
  local res_str = tostring(data):match("ResistanceStart:\r\n(.-)ResistanceEnd");
  print("Resistance Capture : ",res_str);
  resistance = AverageOfDataString(res_str);
  locker:unlockInstrument()
  return resistance,res_str;
end


function SMU_RS.PulseSetup(pulse_number,pulse_level,spectro_trig,dmm_trig,measure_number,trigger_pm)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  if tonumber(pulse_number) == nil and tonumber(pulse_level) == nil then
    print("Parameter is nil, so use the orignal parameter");
  elseif tonumber(pulse_number) ~= nil and tonumber(pulse_level) ~= nil then
    present_pulse_setting.PULSE_NUMBER = pulse_number;
    present_pulse_setting.PULSE_LEVEL = pulse_level;
  else
      print("Parameter Error");
      return;
  end

  if measure_number and tonumber(measure_number) then
    present_pulse_setting.PULSE_MEASURE_NUMBER = tonumber(measure_number);
  -- else
  --   present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
  end 

  local enable_trig_out_pulse_start = 1;
  local enable_trig_out_per_pulse   = 1;

  local enable_trig_out_timely_dio  = 0;
  local enable_trig_out_7510_per_pulse = 0;

  local enable_power_meter_trigger = 0;

  if spectro_trig and tonumber(spectro_trig) == 1 then
    enable_trig_out_timely_dio = 1;
  end

  if dmm_trig and tonumber(dmm_trig) == 1 then
    enable_trig_out_7510_per_pulse = 1;
  end

  if trigger_pm and tonumber(trigger_pm) == 1 then
    enable_power_meter_trigger = 1;
  end

  local cmd = "pulse_setup(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,enable_trig_out_timely_dio,enable_trig_out_7510_per_pulse,num_of_measure_pulses,enable_power_meter_trigger,enable_highc)\r\n";

  cmd = cmd:gsub("num_of_pulses",present_pulse_setting.PULSE_NUMBER);
  cmd = cmd:gsub("pulse_width",present_pulse_setting.PULSE_WIDTH);
  cmd = cmd:gsub("pulse_freq",present_pulse_setting.PULSE_FREQ);
  cmd = cmd:gsub("pulse_on_level",present_pulse_setting.PULSE_LEVEL);
  cmd = cmd:gsub("pulse_all_meas_delay",present_pulse_setting.PULSE_ALL_MEASURE_DELAY);
  cmd = cmd:gsub("NPLC",present_pulse_setting.PULSE_NPLC);
  cmd = cmd:gsub("pulse_all_meas_pts",present_pulse_setting.PULSE_ALL_MEASURE_POINTS);
  cmd = cmd:gsub("pulse_all_meas_interval",present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL);
  -- print("dio trigger at start: ",enable_trig_out_pulse_start);
  -- print("dio trigger per pulse: ",enable_trig_out_per_pulse);
  cmd = cmd:gsub("enable_trig_out_pulse_start",enable_trig_out_pulse_start);
  cmd = cmd:gsub("enable_trig_out_per_pulse",enable_trig_out_per_pulse);
  cmd = cmd:gsub("enable_trig_out_timely_dio",enable_trig_out_timely_dio);
  cmd = cmd:gsub("enable_trig_out_7510_per_pulse",enable_trig_out_7510_per_pulse);

  cmd = cmd:gsub("num_of_measure_pulses",present_pulse_setting.PULSE_MEASURE_NUMBER);

  cmd = cmd:gsub("enable_power_meter_trigger",enable_power_meter_trigger);
  cmd = cmd:gsub("enable_highc",SMU_RS.GetHighCapMode());

  print("The pulse cmd is :"..cmd.."\r\n");
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
end

function SMU_RS.PulseTrigger(raw_data)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  local cmd = "pulse_trigger(print_raw_data)\r\n";
  
  -- if point ~= nil then
  --   cmd = cmd:gsub("pulse_all_meas_pts",point);
  -- else
  --   cmd = cmd:gsub("pulse_all_meas_pts",present_pulse_setting.PULSE_ALL_MEASURE_POINTS);
  -- end

  if raw_data ~= nil then
    cmd = cmd:gsub("print_raw_data",raw_data);
  else
    cmd = cmd:gsub("print_raw_data",present_pulse_setting.PULSE_PRINT_RAW_DATA);
  end

  -- ethernet_smu.ClearBuffer(port_setting.name);
  setDetectString(port_setting.name,frame_end_flag);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
end


function SMU_RS.ReSetDefaultPulseConfig()
    present_pulse_setting.PULSE_NUMBER = DEFAULT_PULSE_NUMBER;
    present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
    present_pulse_setting.PULSE_WIDTH = DEFAULT_PULSE_WIDTH;
    present_pulse_setting.PULSE_FREQ = DEFAULT_PULSE_FREQ;
    present_pulse_setting.PULSE_LEVEL = DEFAULT_PULSE_LEVEL;
    present_pulse_setting.PULSE_ALL_MEASURE_DELAY = DEFAULT_PULSE_ALL_MEASURE_DELAY;  
    present_pulse_setting.PULSE_NPLC = DEFAULT_PULSE_NPLC;  
    present_pulse_setting.PULSE_ALL_MEASURE_POINTS = DEFAULT_PULSE_ALL_MEASURE_POINTS;
    present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL = DEFAULT_PULSE_ALL_MEASURE_INTERNAL;
    present_pulse_setting.PULSE_DIO_TRYIGGER_TYPE = DEFAULT_DIO_TRIGGER_TYPE;
    present_pulse_setting.PULSE_PRINT_RAW_DATA = DEFAULT_PULSE_PRINT_RAW_DATA;

    CONFIG.SMU_PULSE_WIDTH = present_pulse_setting.PULSE_WIDTH;
    CONFIG.SMU_PULSE_FREQ  = present_pulse_setting.PULSE_FREQ;
    return true;
end


function SMU_RS.ConfigPulse(pulse_number,pulse_width,pulse_freq,pulse_level,pulse_all_measure_delay,pulse_nplc,pulse_all_measure_points,pulse_all_measure_interal,pulse_dio_trigger_type,print_raw_data,measure_number)
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  if pulse_number == nil or tonumber(pulse_number) == nil then
    present_pulse_setting.PULSE_NUMBER = DEFAULT_PULSE_NUMBER;
    -- print("Parameter pulse_number Error");
    -- return;
  else
    present_pulse_setting.PULSE_NUMBER = pulse_number;
  end

  if pulse_width == nil or tonumber(pulse_width) == nil then
    present_pulse_setting.PULSE_WIDTH = DEFAULT_PULSE_WIDTH;
    CONFIG.SMU_PULSE_WIDTH = present_pulse_setting.PULSE_WIDTH;
    -- print("Parameter pulse_width Error");
    -- return;
  else
    present_pulse_setting.PULSE_WIDTH = pulse_width;
    CONFIG.SMU_PULSE_WIDTH = present_pulse_setting.PULSE_WIDTH;
  end

  if pulse_freq == nil or tonumber(pulse_freq) == nil then
    present_pulse_setting.PULSE_FREQ = DEFAULT_PULSE_FREQ;
    CONFIG.SMU_PULSE_FREQ  = present_pulse_setting.PULSE_FREQ;
    -- print("Parameter pulse_freq Error");
    -- return;
  else
    present_pulse_setting.PULSE_FREQ = pulse_freq;
    CONFIG.SMU_PULSE_FREQ  = present_pulse_setting.PULSE_FREQ;
  end

  if pulse_level == nil or tonumber(pulse_level) == nil then
    present_pulse_setting.PULSE_LEVEL = DEFAULT_PULSE_LEVEL;
    -- print("Parameter pulse_level Error");
    -- return;
  else
    present_pulse_setting.PULSE_LEVEL = pulse_level;
  end

  if pulse_all_measure_delay == nil or tonumber(pulse_all_measure_delay) == nil then
    present_pulse_setting.PULSE_ALL_MEASURE_DELAY = DEFAULT_PULSE_ALL_MEASURE_DELAY;
    -- print("Parameter pulse_all_measure_delay Error");
    -- return;
  else
    present_pulse_setting.PULSE_ALL_MEASURE_DELAY = pulse_all_measure_delay;  
  end

  if pulse_nplc == nil or tonumber(pulse_nplc) == nil then
    present_pulse_setting.PULSE_NPLC = DEFAULT_PULSE_NPLC;
    -- print("Parameter pulse_nplc Error");
    -- return;
  else
    present_pulse_setting.PULSE_NPLC = pulse_nplc; 
  end

  if pulse_all_measure_points == nil or tonumber(pulse_all_measure_points) == nil then
    present_pulse_setting.PULSE_ALL_MEASURE_POINTS = DEFAULT_PULSE_ALL_MEASURE_POINTS;
    -- print("Parameter pulse_all_measure_points Error");
    -- return;
  else
    present_pulse_setting.PULSE_ALL_MEASURE_POINTS = pulse_all_measure_points;
  end

  if pulse_all_measure_interal == nil or tonumber(pulse_all_measure_interal) == nil then
    present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL = DEFAULT_PULSE_ALL_MEASURE_INTERNAL;
    -- print("Parameter pulse_all_measure_interal Error");
    -- return;
  else
    present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL = pulse_all_measure_interal;
  end

  if measure_number and tonumber(measure_number) then
    present_pulse_setting.PULSE_MEASURE_NUMBER = tonumber(measure_number);
  else
    present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
  end
  locker:unlockInstrument()
  -- present_pulse_setting.PULSE_NUMBER = pulse_number;
  -- present_pulse_setting.PULSE_WIDTH = pulse_width;
  -- present_pulse_setting.PULSE_FREQ = pulse_freq;
  -- present_pulse_setting.PULSE_LEVEL = pulse_level;
  -- present_pulse_setting.PULSE_ALL_MEASURE_DELAY = pulse_all_measure_delay;  
  -- present_pulse_setting.PULSE_NPLC = pulse_nplc;  
  -- present_pulse_setting.PULSE_ALL_MEASURE_POINTS = pulse_all_measure_points;
  -- present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL = pulse_all_measure_interal;
  

  -- present_pulse_setting.PULSE_DIO_TRYIGGER_TYPE = pulse_dio_trigger_type;
  -- present_pulse_setting.PULSE_PRINT_RAW_DATA = print_raw_data;

end

function SMU_RS.PulseRun()
  locker:lockInstrument()
  if connect_state == false then
     print("Connect Error");
     return;
  end

  -- local cmd = [[
  -- smua.source.output = smua.OUTPUT_OFF
  -- smua.source.func = smua.OUTPUT_DCVOLTS
  -- smua.source.rangei = 0.0001
  -- smua.source.limiti = 0.0001
  -- smua.source.levelv = -4
  -- smua.source.output = smua.OUTPUT_ON
  -- print("Operation Done!")
  -- --]]
  local cmd = "pulse_trigger(0)\r\n";
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
  return true;  
end

--call the pulseinterface api: pulse_current_N(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,print_raw_data)
function SMU_RS.PulseCurrentOutput(pulse_number,pulse_level,trigger_start,trigger_per,measure_number,trigger_pm)
  locker:lockInstrument()
  local voltage = {};
  local current = {};
  
  if connect_state == false then
     print("Connect Error");
     return;
  end

  if tonumber(pulse_number) == nil and tonumber(pulse_level) == nil then
    print("Parameter is nil, so use the orignal parameter");
  elseif tonumber(pulse_number) ~= nil and tonumber(pulse_level) ~= nil then
    present_pulse_setting.PULSE_NUMBER = pulse_number;
    present_pulse_setting.PULSE_LEVEL = pulse_level;  
  else
      print("Parameter Error");
      return;
  end 
  
  local enable_trig_out_pulse_start =1
  local enable_trig_out_per_pulse=1
  local enable_power_meter_trigger=0

  if trigger_start and tonumber(trigger_start)==0 then
    enable_trig_out_pulse_start = 0
  end

  if trigger_per and tonumber(trigger_per)==0 then 
    enable_trig_out_per_pulse = 0
  end

  if trigger_pm and tonumber(trigger_pm)==1 then 
    enable_power_meter_trigger = 1
  end

  -- if (tonumber(present_pulse_setting.PULSE_DIO_TRYIGGER_TYPE) ~= tonumber(SMU_RS.PULSE_TRIGGER_PER_PULSE)) then
  --   enable_trig_out_pulse_start = 1;
  --   enable_trig_out_per_pulse = 0;
  -- else
  --   enable_trig_out_pulse_start = 0;
  --   enable_trig_out_per_pulse = 1;
  -- end

  if measure_number and tonumber(measure_number) then
    present_pulse_setting.PULSE_MEASURE_NUMBER = tonumber(measure_number);
  -- else
  --   present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
  end 

  --pulse_current_N(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,print_raw_data,num_of_measure_pulses,enable_power_meter_trigger,enable_timely_dio_out,enable_dio_out_7510_per_pulse,enable_highc)
  local cmd = "reset()\r\npulse_current_N(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,print_raw_data,num_of_measure_pulses,enable_power_meter_trigger,enable_timely_dio_out,enable_dio_out_7510_per_pulse,enable_highc)\r\n";

  cmd = cmd:gsub("num_of_pulses",present_pulse_setting.PULSE_NUMBER);
  cmd = cmd:gsub("pulse_width",present_pulse_setting.PULSE_WIDTH);
  cmd = cmd:gsub("pulse_freq",present_pulse_setting.PULSE_FREQ);
  cmd = cmd:gsub("pulse_on_level",present_pulse_setting.PULSE_LEVEL);
  cmd = cmd:gsub("pulse_all_meas_delay",present_pulse_setting.PULSE_ALL_MEASURE_DELAY);
  cmd = cmd:gsub("NPLC",present_pulse_setting.PULSE_NPLC);
  cmd = cmd:gsub("pulse_all_meas_pts",present_pulse_setting.PULSE_ALL_MEASURE_POINTS);
  cmd = cmd:gsub("pulse_all_meas_interval",present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL);
  -- print("dio trigger at start: ",enable_trig_out_pulse_start);
  -- print("dio trigger per pulse: ",enable_trig_out_per_pulse);
  cmd = cmd:gsub("enable_trig_out_pulse_start",enable_trig_out_pulse_start);
  cmd = cmd:gsub("enable_trig_out_per_pulse",enable_trig_out_per_pulse);
  cmd = cmd:gsub("print_raw_data",present_pulse_setting.PULSE_PRINT_RAW_DATA);

  cmd = cmd:gsub("num_of_measure_pulses",present_pulse_setting.PULSE_MEASURE_NUMBER);

  cmd = cmd:gsub("enable_power_meter_trigger",enable_power_meter_trigger);
  cmd = cmd:gsub("enable_timely_dio_out",0);
  cmd = cmd:gsub("enable_dio_out_7510_per_pulse",0);
  cmd = cmd:gsub("enable_highc",SMU_RS.GetHighCapMode());

  print("The pulse cmd is :"..cmd.."\r\n");
  setDetectString(port_setting.name,frame_end_flag);
  local timeout = 2000;
  if present_pulse_setting.PULSE_PRINT_RAW_DATA == 1 then
    timeout = 5000;
  end
  -- ethernet_smu.ClearBuffer(port_setting.name);
  local data = SMU_RS.sendReceive(port_setting.name,cmd,timeout);

  print("SMU Return :");
  print(data);
  
  ------Get Voltage
  local volt_str = tostring(data):match("Voltage:(.-)Time:")
  print("Voltage Capture : ",volt_str);
  voltage = AverageOfDataString(volt_str);  
  print("#########ave :",voltage);
  
  -----Get Current
  local curr_str = tostring(data):match("Current:(.-)Voltage:");
  print("Current Capture : ",curr_str);
  local current = AverageOfDataString(curr_str);

  currPeak_str = nil;
  currPeak_str = tostring(tostring(data):match("CurrentPeaks:(.-)VoltPeaks:"));
  currPeak_str = string.gsub(currPeak_str,"\r","");
  currPeak_str = string.gsub(currPeak_str,"\n","");
  print("Current Peaks Capture : ",currPeak_str);

  voltPeak_str = nil;
  voltPeak_str = tostring(tostring(data):match("VoltPeaks:(.-)PeaksEnd:"));
  voltPeak_str = string.gsub(voltPeak_str,"\r","");
  voltPeak_str = string.gsub(voltPeak_str,"\n","");
  print("Voltage Peaks Capture : ",voltPeak_str);
  
  local raw_current = tostring(data):match("Current_RAW_DATA:(.-)Voltage_RAW_DATA:");
  local raw_voltage = tostring(data):match("Voltage_RAW_DATA:(.-)Time_RAW_DATA:");
  local raw_time = tostring(data):match("Time_RAW_DATA:(.-)RAW_DATA_END");
  UpdateRawDataBuffer(raw_voltage,raw_current,raw_time);
  locker:unlockInstrument()
  return voltage,current,voltPeak_str,currPeak_str;
end

function SMU_RS.PulseWithoutData(pulse_number,pulse_level,trigger_start,trigger_per,measure_number,trigger_pm)
  locker:lockInstrument()
  local voltage = {};
  local current = {};
  
  if connect_state == false then
     print("Connect Error");
     return;
  end

  if tonumber(pulse_number) == nil and tonumber(pulse_level) == nil then
    print("Parameter is nil, so use the orignal parameter");
  elseif tonumber(pulse_number) ~= nil and tonumber(pulse_level) ~= nil then
    present_pulse_setting.PULSE_NUMBER = pulse_number;
    present_pulse_setting.PULSE_LEVEL = pulse_level; 
  else
      print("Parameter Error");
      return;
  end 

  local enable_trig_out_pulse_start =1
  local enable_trig_out_per_pulse=1
  local enable_power_meter_trigger=0

  if trigger_start and trigger_start==0 then
    enable_trig_out_pulse_start = 0
  end

  if trigger_per and trigger_per==0 then 
    enable_trig_out_per_pulse = 0
  end

  if trigger_pm and tonumber(trigger_pm)==1 then 
    enable_power_meter_trigger = 1
  end

  -- if (tonumber(present_pulse_setting.PULSE_DIO_TRYIGGER_TYPE) ~= tonumber(SMU_RS.PULSE_TRIGGER_PER_PULSE)) then
  --   enable_trig_out_pulse_start = 1;
  --   enable_trig_out_per_pulse = 0;
  -- else
  --   enable_trig_out_pulse_start = 0;
  --   enable_trig_out_per_pulse = 1;
  -- end  
  if measure_number and tonumber(measure_number) then
    present_pulse_setting.PULSE_MEASURE_NUMBER = tonumber(measure_number);
  -- else
  --   present_pulse_setting.PULSE_MEASURE_NUMBER = DEFAULT_PULSE_MEASURE_NUMBER;
  end 

  local cmd = "reset()\r\npulse_current_N(num_of_pulses, pulse_width, pulse_freq,pulse_on_level,pulse_all_meas_delay,NPLC,pulse_all_meas_pts,pulse_all_meas_interval,enable_trig_out_pulse_start,enable_trig_out_per_pulse,print_raw_data,num_of_measure_pulses,enable_power_meter_trigger,enable_timely_dio_out,enable_dio_out_7510_per_pulse,enable_highc)\r\n";

  cmd = cmd:gsub("num_of_pulses",present_pulse_setting.PULSE_NUMBER);
  cmd = cmd:gsub("pulse_width",present_pulse_setting.PULSE_WIDTH);
  cmd = cmd:gsub("pulse_freq",present_pulse_setting.PULSE_FREQ);
  cmd = cmd:gsub("pulse_on_level",present_pulse_setting.PULSE_LEVEL);
  cmd = cmd:gsub("pulse_all_meas_delay",present_pulse_setting.PULSE_ALL_MEASURE_DELAY);
  cmd = cmd:gsub("NPLC",present_pulse_setting.PULSE_NPLC);
  cmd = cmd:gsub("pulse_all_meas_pts",present_pulse_setting.PULSE_ALL_MEASURE_POINTS);
  cmd = cmd:gsub("pulse_all_meas_interval",present_pulse_setting.PULSE_ALL_MEASURE_INTERNAL);
  -- print("dio trigger at start: ",enable_trig_out_pulse_start);
  -- print("dio trigger per pulse: ",enable_trig_out_per_pulse);
  cmd = cmd:gsub("enable_trig_out_pulse_start",enable_trig_out_pulse_start);
  cmd = cmd:gsub("enable_trig_out_per_pulse",enable_trig_out_per_pulse);

  cmd = cmd:gsub("num_of_measure_pulses",present_pulse_setting.PULSE_MEASURE_NUMBER);

  cmd = cmd:gsub("enable_power_meter_trigger",enable_power_meter_trigger);
  cmd = cmd:gsub("enable_timely_dio_out",0);
  cmd = cmd:gsub("enable_dio_out_7510_per_pulse",0);
  cmd = cmd:gsub("enable_highc",SMU_RS.GetHighCapMode());

  if tonumber(pulse_number) == 0 then
    cmd = cmd:gsub("print_raw_data",0);
  else
    cmd = cmd:gsub("print_raw_data",present_pulse_setting.PULSE_PRINT_RAW_DATA);
  end
  print("The pulse cmd is :"..cmd.."\r\n");
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
end

--[[
function SMU_RS.GetPulseSequenceData(timeout)
  local voltage = {};
  local current = {};
  local time_out;
  
  if connect_state == false then
     print("Connect Error");
     return -999,-999;
  end

  time_out = tonumber(timeout);
  if time_out == nil then
    time_out = 5000;
  end

  setDetectString(port_setting.name,frame_end_flag);

  ethernet_smu.WaitForString(port_setting.name,time_out);
  local data = ethernet_smu.ReadString(port_setting.name);

  print("SMU Return :");
  print(data);
  
  ------Get Voltage
  local volt_str = tostring(data):match("Voltage:(.-)Time:")
  print("Voltage Capture : ",volt_str);
  voltage = AverageOfDataString(volt_str);  
  print("#########ave :",voltage);
  
  -----Get Current
  local curr_str = tostring(data):match("Current:(.-)Voltage:");
  print("Current Capture : ",curr_str);
  local current = AverageOfDataString(curr_str);

  currPeak_str = nil;
  currPeak_str = tostring(tostring(data):match("CurrentPeaks:(.-)VoltPeaks:"));
  currPeak_str = string.gsub(currPeak_str,"\r","");
  currPeak_str = string.gsub(currPeak_str,"\n","");
  print("Current Peaks Capture : ",currPeak_str);

  voltPeak_str = nil;
  voltPeak_str = tostring(tostring(data):match("VoltPeaks:(.-)PeaksEnd:"));
  voltPeak_str = string.gsub(voltPeak_str,"\r","");
  voltPeak_str = string.gsub(voltPeak_str,"\n","");
  print("Voltage Peaks Capture : ",voltPeak_str);
  
  local raw_current = tostring(data):match("Current_RAW_DATA:(.-)Voltage_RAW_DATA:");
  local raw_voltage = tostring(data):match("Voltage_RAW_DATA:(.-)Time_RAW_DATA:");
  local raw_time = tostring(data):match("Time_RAW_DATA:(.-)RAW_DATA_END");
  UpdateRawDataBuffer(raw_voltage,raw_current,raw_time);

  return voltage,current,voltPeak_str,currPeak_str;  
end
--]]

function SMU_RS.EnablePulseRawData()
  present_pulse_setting.PULSE_PRINT_RAW_DATA = 1;
end

function SMU_RS.DisablePulseRawData()
  present_pulse_setting.PULSE_PRINT_RAW_DATA = 0;
end

function SMU_RS.channelReset()
  locker:lockInstrument()
  local cmd = channelTab[args.id+1]..".reset()"
  writeString(port_setting.name,cmd);
  locker:unlockInstrument()
  time_utils.delay(20);
  return true;
end

function SMU_RS.Reset()
  --Need Confirm With Vendor;
  local cmd = [[
    reset()
    abort
    reset()
    *RST
    smua.reset()
  ]]
  -- print(cmd)
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);
  time_utils.delay(20);
  return true;
end

--Return the Raw Data from the local buffer;
--each time use smu to measure, the buffer will be refreshed;
function SMU_RS.GetRawData()
  return voltage_raw_buffer,current_raw_buffer,timestamp_raw_buffer;
end

-- function SMU_RS.StartZMQ(szlocalIp,nPublisherPort,nReplyerPort)
--   ethernet_smu.StartZMQ(port_setting.name,szlocalIp,nPublisherPort,nReplyerPort);
-- end

-- function SMU_RS.StopZMQ()
--   ethernet_smu.StopZMQ(port_setting.name);
-- end

function SMU_RS.GetPulseData()
  -- body
  return voltPeak_str,currPeak_str;
end

function SMU_RS.getPusleWidth()
  -- body
  return present_pulse_setting.PULSE_WIDTH * 1000;
end

function SMU_RS.SetSMUHighResOffMode()
  --Need Confirm With Vendor;
  local cmd = "SetSMUHighResOffMode()\r\n"
  -- print(cmd)
  -- ethernet_smu.ClearBuffer(port_setting.name);
  writeString(port_setting.name,cmd);

  return true;
end

return SMU_RS;