local HWIO = {}


HWIO.RelayTable = {

        

    TYPE = { 
        CONNECT    =  {  IO = { { 9, 0 } } },
        DISCONNECT =  {  IO = { { 9, 1 } } },
    },
    TYPEC_POWERON  =  { IO = { { 1, 1 } } },

    DISCONNECT_TYPE_C      = { IO = { { 1, 0 } } },

    PSU_IN_DET = { IO = { { 3, 1 }, { 4, 0 }, { 5, 0 }, { 6, 1 } } },

    PWR_DUT_CURR_MEAS   = { IO = { { 6, 1 }, { 10, 1 } } },

    TYPEC_CURR_MEAS_GAIN10      = {IO = {{3,0}, {4,0}, {5,0}, {6,1}, {10,1}, {11, 1}} },
    PWR_DUT_CURR_MEAS_GAIN10      = { IO = { { 6, 1 }, { 10, 1 }, { 11, 1 } } },
    RX_5V0_VMEAS      = { IO = { { 3, 0 }, { 4, 1 }, { 5, 0 }, { 6, 1 } } },
    RLOAD_CURR_SNS_VMEAS =      { IO  = { { 3, 0 }, { 4, 0 }, { 5, 1 }, { 6, 1 } } },

    RLOAD_CURR_SNS_VMEAS_GAIN10 =       { IO = { { 12, 1 } } },
    RLOAD_CURR_SNS_VMEAS_GAIN1  =       { IO = { { 12, 0 } } },

    ENABLE =       { IO = { { 7, 1 } } },
    BIT16  =       { IO = { { 16, 1 } } },
    DISCONNECT_ALL     = { IO = { { 1, 0 }, { 3, 0 }, { 4, 0 },{ 6, 0 },  { 7, 0 }, { 9, 0 },{ 10, 0 }, { 11, 0 }, { 12, 0 } } },
}

return HWIO
