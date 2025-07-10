local HWIO = {}


HWIO.RelayTable = {

    

    SUPPLY_VCC_3V  = {
        CONNECT    = { IO = { { 9, 1 }, { 11, 1 } } },
        DISCONNECT = { IO = { { 9, 0 }, { 11, 0 } } },   
    },

    SHORT_10OHM    =  { 
        CONNECT    =  {  IO = { { 13, 1 } } },
        DISCONNECT =  {  IO = { { 13, 0 } } },
    },

    CLKTEST        =  { 
        CONNECT    =  {  IO = { { 28, 0 } } },
        DISCONNECT =  {  IO = { { 28, 1 } } },
    },

    UART_CONNECT   =  { 
        CONNECT    =  {  IO = { { 12, 1 } } },
        DISCONNECT =  {  IO = { { 12, 0 } } },
    },

    OA1_WRK_4700   =  { 
        CONNECT    =  {  IO = { { 16, 1 } } },
        DISCONNECT =  {  IO = { { 16, 0 } } },
    },
  
    OA1_WRK_15K    =  { 
        CONNECT    =  {  IO = { { 18, 1 } } },
        DISCONNECT =  {  IO = { { 18, 0 } } },
    },

    OA1_WRK_4320   =  { 
        CONNECT    =  {  IO = { { 17, 1 } } },
        DISCONNECT =  {  IO = { { 17, 0 } } },
    },

    IND1_23uA       =  { 
        CONNECT    =  {  IO = { { 14, 1 } } },
        DISCONNECT =  {  IO = { { 14, 0 } } },
    },

    IND1_90K       =  { 
        CONNECT    =  {  IO = { { 14, 1 } } },
        DISCONNECT =  {  IO = { { 14, 0 } } },
    },

    IND2_23uA       =  { 
        CONNECT    =  {  IO = { { 15, 1 } } },
        DISCONNECT =  {  IO = { { 15, 0 } } },
    },

    IND2_90K       =  { 
        CONNECT    =  {  IO = { { 15, 1 } } },
        DISCONNECT =  {  IO = { { 15, 0 } } },
    },

    CHANNEL_RES    =  { 
        CONNECT    =  {  IO = { { 14, 1 }, { 15, 1 }, { 16, 1 }, { 17, 1 }, { 18, 1 } } },
        DISCONNECT =  {  IO = { { 14, 0 }, { 15, 0 }, { 16, 0 }, { 17, 0 }, { 18, 0 } } },
    },

    SWITCH_SST       =  { 
        CONNECT    =  {  IO = { { 29, 1 } } },
        DISCONNECT =  {  IO = { { 29, 0 } } },
    },

    SW2_TO_GND  = { 
        CONNECT    =  {  IO = { { 20, 1 } } },
        DISCONNECT =  {  IO = { { 20, 0 } } },
    },

    SW1_TO_GND  = { 
        CONNECT    =  {  IO = { { 19, 1 } } },
        DISCONNECT =  {  IO = { { 19, 0 } } },
    },

    TXOUT_3K   = { 
        CONNECT    =  {  IO = { { 23, 1 } } },
        DISCONNECT =  {  IO = { { 23, 0 } } },
    },

    MEAS_CURR_1 = { 
        CONNECT    =  {  IO = { { 10, 1 } } },
        DISCONNECT =  {  IO = { { 10, 0 } } },
    },

    MEAS_CURR_2 = { 
        CONNECT    =  {  IO = { { 9, 0 } } },
        DISCONNECT =  {  IO = { { 9, 1 } } },
    },

    MEAS_CLK = { IO = { { 1, 1 }, { 2, 1 }, { 3, 1 }, { 4, 1 }, { 5, 1 }, { 26, 0 }, { 27, 0 }, { 28, 0 } } },

    OA1_WRK_OPEN   = { IO = { { 16, 0 }, { 17, 0 }, { 18, 0 } } },

    MEAS_TXOUT      = { IO = { { 1, 1 }, { 2, 1 }, { 3, 0 }, { 4, 1 }, { 5, 1 }, { 26, 0 }, { 27, 0 }, { 21, 1 } } },

    MEAS_TEST =      { IO  = { { 1, 1 }, { 2, 1 }, { 3, 0 }, { 4, 0 }, { 5, 1 }, { 26, 0 }, { 27, 0 } } },

    MEAS_VCCmfg =       { IO = { { 1, 0 }, { 2, 0 }, { 3, 0 }, { 4, 0 }, { 5, 1 }, { 26, 0 }, { 27, 0 } } },

    MEAS_DAC1_VREF  = { IO = { { 24, 1 }, { 26, 0 }, { 27, 1 } } }, 

    MEAS_2V5        = { IO = { { 1, 0 }, { 2, 1 }, { 3, 0 }, { 4 ,1 }, { 5, 1 }, { 22, 0 }, { 23, 0 }, { 25, 0 }, { 26 , 0} , { 27, 0 }} },

    REMOVE_DMM      = { IO = { { 1, 0 }, { 2, 0 }, { 3, 0 }, { 4 ,0 }, { 5, 0 }, { 22, 0 }, { 23, 0 }, { 24, 0 },{ 25, 0 }, { 26 , 0} , { 27, 0 }} },

    MEAS_IND1_1K    = { IO = { { 22, 0 }, { 23, 1 }, { 25, 0 }, { 26 , 1} } },

    MEAS_IND1       = { IO = { { 22, 0 }, { 23, 0 }, { 25, 0 }, { 26 , 1} } },

    MEAS_IND2_1K    = { IO = { { 22, 1 }, { 23, 1 }, { 25, 1 }, { 26 , 1} } },
        
    MEAS_VDAC0    = { IO = { { 1, 1 }, { 2, 0 }, { 3, 0 }, { 4 ,1 }, { 5, 1 }, { 26, 0 }, { 27, 0 } } },

    MEAS_VDAC1    = { IO = { { 1, 1 }, { 2, 0 }, { 3, 1 }, { 4, 0 }, { 5, 1 }, { 26, 0 } , { 27, 0 } } },

    MEAS_OA1_WRK  = { IO = { { 1, 0 }, { 2, 0 }, { 3, 0 }, { 4, 1 }, { 5, 1 }, { 26, 0 } , { 27, 0 } } },

    MEAS_A1_POS   = { IO = { { 1, 1 }, { 2, 0 }, { 3, 0 }, { 4, 0 }, { 5, 1 }, { 26, 0 } , { 27, 0 } } },

    MEAS_OA1_1    = { IO = { { 1, 0 }, { 2, 1 }, { 3, 1 }, { 4, 0 }, { 5, 1 }, { 26, 0 } , { 27, 0 } } },

    MEAS_VREF     = { IO = { { 1, 1 }, { 2, 1 }, { 3, 1 }, { 4, 0 } ,{ 5, 1 }, { 26, 0 }, { 27, 0 } } },

    MEAS_PEAK_VOLT = { IO = { { 24, 0 } ,{ 26, 0 }, { 27, 1 } } },

    MEAS_BEEPER = { IO = { { 24, 0 } ,{ 26, 0 }, { 27, 1 } } },

    MEAS_P6_GND = { IO = { { 1, 1 }, { 2, 0 }, { 3, 0 }, { 4 ,0 }, { 5, 1 }, { 22, 0 }, { 23, 0 }, { 25, 0 }, { 24, 0 }, { 26 , 0 } , { 27, 0 } } },

    MEAS_VTS_DIV = { IO = { { 1, 0 }, { 2, 0 }, { 3, 0 }, { 4 ,0 }, { 5, 0 }, { 24 , 1 } ,{ 26 , 0 } , { 27, 1 } } },

}

return HWIO
