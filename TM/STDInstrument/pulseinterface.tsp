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
      local meas_range_v=6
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
  