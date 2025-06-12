local arm_cmd_table = {
    all = {
        {cmd = "version", parse_str = "(ARM_Core_App_MSP430ScreenTest)"},
        {cmd = "resetio", parse_str = "%(OK%),(done)"}, {cmd = "exio1_set", parse_str = "done"},
        {cmd = "exio1_get", parse_str = "%((.*)%),done"}, {cmd = "set_eload", parse_str = "set eload curr ok"},
        {cmd = "read_vbus_volt", parse_str = ":([+-]?%d*%.?%d*)%s*"},
        {cmd = "read_vbus_curr", parse_str = ":([+-]?%d*%.?%d*)%s*"},
        {cmd = "read_eload_curr", parse_str = ":([+-]?%d*%.?%d*)%s*"},
        {cmd = "read_batt_volt", parse_str = ":([+-]?%d*%.?%d*)%s*"},
        {cmd = "read_detect_l", parse_str = "DUT_DETECT_L:(%d)"},
        {cmd = "read_detect_r", parse_str = "DUT_DETECT_R:(%d)"},
        {cmd = "read_adc_volt", parse_str = ":([+-]?%d*%.?%d*)%s*"},
        {cmd = "gpio_get", parse_str = "%(%w+=(.*)%),done"},
        {cmd = "freq_meas_data_read", parse_str = "%(Freq=(.+)%),done"}, {cmd = "SOUR:CC:LEV", parse_str = "(.*)"},
        {cmd = "SOUR:DC:LEV", parse_str = "(.*)"},

        {cmd = "UART 5,\"SOUR:CURR:LOW", parse_str = "SET_ELOAD_CURR_LOW:([^ ]+) (%a+)"},
        {cmd = "UART 5,\"MEAS:CURR:LOW?", parse_str = "ELOAD_CURR_LOW:([^ ]+) (%a+)"},
        -- {cmd = "UART", parse_str = "%s*([%S ]+)%s*"},
        {cmd = "UART 6,\"io_set", parse_str = "ok"}, {cmd = "UART 6,\"io_write", parse_str = "ok"},
        {cmd = "UART 6,\"adc_read", parse_str = "vol : ([+-]?%d*%.?%d*) (%a+)"},
        {cmd = "UART 6,\"uart_test", parse_str = "(uart_test %d)"},
        {cmd = "UART 6,\"ldo_en", parse_str = "(ldo_en %d)"},
        {cmd = "UART 6,\"adc_cfg", parse_str = "adc_cfg ([pP]+%d%.%d int)"},
        {cmd = "UART 6,\"adc_enable", parse_str = "(adc_enable %d)"},
        {cmd = "UART 4,\"uart0 test", parse_str = "(uart0 test)"},
        {cmd = "UART 6,\"ver", parse_str = "(V.*)build_time"}, {cmd = "UART 6,\"chip_id", parse_str = "id :(.*)"},
        {cmd = "UART 6,\"sn_write", parse_str = "write ok"}, {cmd = "UART 6,\"sn_read", parse_str = "sn:([%d%a]+)\r\n"},
        {cmd = "UART 6,\"pwm_out", parse_str = "ok"}, {cmd = "UART 6,\"pwm_count", parse_str = "pwm count= (.*)us"},
        {cmd = "UART 6,\"pwm_stop", parse_str = "ok"}, {cmd = "UART 6,\"rtc_clk_en", parse_str = "ok"},
        {cmd = "UART 6,\"spi_cfg", parse_str = "ok"}, {cmd = "UART 6,\"spi_write", parse_str = "rcv%s+(.*)h"},
        {cmd = "UART 6,\"i2c_cfg", parse_str = "ok"}, {cmd = "UART 6,\"i2c_write i2c0", parse_str = "data%s+(.*)h"},
        {cmd = "UART 6,\"i2c_write i2c1", parse_str = "rcv%s+(.*)h"}

    }
}

return arm_cmd_table
