local HWIO = {}

HWIO.critical = "100";

HWIO.SupplyTable = {

    VO1 = {
        DAC = "A", -- DAC D
        -- DIVIDEADC_SWITCH = 1.6615,--when set to ARM, voltage=voltage/1.62.
    },

}

HWIO.MeasureTable = {
        I_SOURCE_SAMPLE        = { IO = { {16, 0}, { 13, 0 }, { 14, 0 }, { 15, 0 }, {16, 1}, }, },
        DUT_HV_8V_CURRENT      = { IO = { {16, 0}, { 13, 0 }, { 14, 0 }, { 15, 1 }, {16, 1}, }, },
        DUT_VDD_D_CURRENT      = { IO = { {16, 0}, { 13, 0 }, { 14, 1 }, { 15, 0 }, {16, 1}, }, },     --set Doppler to Idle mode 
        DUT_VDD_Y_CURRENT      = { IO = { {16, 0}, { 13, 0 }, { 14, 1 }, { 15, 1 }, {16, 1}, }, },
        V_300mV                = { IO = { {16, 0}, { 13, 1 }, { 14, 0 }, { 15, 0 }, {16, 1}, }, },
        NTC_TEST_P             = { IO = { {16, 0}, { 13, 1 }, { 14, 0 }, { 15, 1 }, {16, 1}, }, },
        DUT_ANODE_VOLTAGE      = { IO = { {16, 0}, { 13, 1 }, { 14, 1 }, { 15, 0 }, {16, 1}, }, },
        DISCONNECT             = { IO = { {16, 0}, }, },
        
}




HWIO.RelayTable = {

    SUPPLY_VDD_D_3V={
       CONNECT       = { IO = { {13,1},{1,1},{0,1}, },},
       DISCONNECT    = { IO = { {13,0},{1,1},{0,0}, },},   
    },

    -- SUPPLY_VDD_Y_3V={
    --    CONNECT       = { IO = { {1,1},{7,1}, },}, 
    --    DISCONNECT    = { IO = { {1,0},{7,0}, },},      
    -- },
    RELAY_VDD_D_3V={
       CONNECT       = { IO = { {1,1} },},
       DISCONNECT    = { IO = { {1,0} },},   
    },
    
    SUPPLY_HV_8V={
       CONNECT       = { IO = { {3,1},{2,1}, },}, 
       DISCONNECT    = { IO = { {3,0},{2,0}, },},      
    },

     SUPPLY_HV_8V_ENABLE={
       CONNECT       = { IO = { {3,1}, },}, 
       DISCONNECT    = { IO = { {3,0}, },},      
    },

     SUPPLY_HV_8V_OUTPUT={
       CONNECT       = { IO = { {2,1}, },}, 
       DISCONNECT    = { IO = { {2,0}, },},      
    },

    SUPPLY_HV_0V={
       CONNECT       = { IO = { {3,1},{2,0}, },}, 
       DISCONNECT    = { IO = { {3,0},{2,0}, },},      
    },

    SUPPLY_HV_0V_ENABLE={
       CONNECT       = { IO = { {3,1}, },}, 
       DISCONNECT    = { IO = { {3,0}, },},      
    },

    SUPPLY_HV_0V_OUTPUT={
       CONNECT       = { IO = { {2,0}, },}, 
       DISCONNECT    = { IO = { {2,0}, },},      
    },

    -- DMMReadModel = {
    --     VOLTAGE      = { IO = { { 5, 1 },{ 4, 0 }, }, },
    --     LOW_CURRENT  = { IO = { { 5, 0 },{ 4, 0 }, }, },
    --     BIG_CURRENT  = { IO = { { 5, 0 },{ 4, 1 }, }, },
    -- },


   --  NTCSwitchAI = {
   --      NTC_P_TO_TEC_NTC      = { IO = { { 11, 0 }, { 10, 1 }, }, },
   --      NTC_P_TO_DUT_NTC1     = { IO = { { 11, 1 }, { 10, 0 }, }, },
   --      NTC_P_TO_DUT_NTC2     = { IO = { { 11, 1 }, { 10, 1 }, }, },
   --  },

   -- DUT_SDA_D_CTRL={
   --     DUT_D_CONNECT      ={ IO = { {9,0}, },},
   --     DISCONNECT         ={ IO = { {9,1}, },},
   -- },

   -- DUT_STATUS_CTRL={
   --     CONNECT            ={ IO = { {2,1}, },},
   --     DISCONNECT         ={ IO = { {2,0}, },},
   -- },

   -- DUT_SDA_Y_CTRL={
   --     DUT_Y_CONNECT      ={ IO = { {1,1}, },},
   --     DISCONNECT         ={ IO = { {1,0}, },},
   -- },

   -- DUT_ANODE_MCU_CTRL={
   --      DUT_ANODE_TO_CURR_P_SUPPLY     ={ IO = { {3,1}, },},    
   --      DUT_ANODE_TO_ANODE_P_INPUT     ={ IO = { {3,0}, },},    
   -- },

   -- VDD_D_3V_SHDN ={
   --     CONNECT     = { IO = { {8,1}, },},
   --     DISCONNECT  = { IO = { {8,0}, },},
   -- },

   -- VDD_Y_3V_SHDN ={
   --     CONNECT     = { IO = { {7,1}, },},
   --     DISCONNECT  = { IO = { {7,0}, },},
   -- },

   -- VCC_HV_8V_SHDN ={
   --     CONNECT     = { IO = { {6,1}, },},
   --     DISCONNECT  = { IO = { {6,0}, },},
   -- },

   -- DUT_ANODE_RIPPLE_CTRL={
   --     DUT_ANODE_P_CONNECT_TO_RIPPLE    ={ IO = { {25,1}, },},    
   --     DUT_ANODE_P_INPUT_OPEN           ={ IO = { {25,0}, },},    
   -- },

   -- I_CTRL_EN ={
   --     CONNECT     ={ IO = { {12,1}, },},
   --     DISCONNECT  ={ IO = { {12,0}, },},
   -- },

   -- DUT_HV_CTRL ={
   --     CONNECT     = { IO = { {26,1}, },},
   --     DISCONNECT  = { IO = { {26,0}, },},
   -- },
   -- CAMERA_CTRL_1 ={
   --     CONNECT     = { IO = { {27,1}, },},
   --     DISCONNECT  = { IO = { {27,0}, },},
   -- },
   -- CAMERA_CTRL_2 ={
   --     CONNECT     = { IO = { {28,1}, },},
   --     DISCONNECT  = { IO = { {28,0}, },},
   -- },
   -- CAMERA_CTRL_3 ={
   --     CONNECT     = { IO = { {29,1}, },},
   --     DISCONNECT  = { IO = { {29,0}, },},
   -- },
   RELAY_CTRL_1 ={
       CONNECT     = { IO = { {11,0}, },},
       DISCONNECT  = { IO = { {11,1}, },},
   },
   -- RELAY_CTRL_2 ={
   --     CONNECT     = { IO = { {31,1}, },},
   --     DISCONNECT  = { IO = { {31,0}, },},
   -- },
   DUT_ATEST_CTRL ={
       CONNECT     = { IO = { {12,1}, },},
       DISCONNECT  = { IO = { {12,0}, },},
   },

   ENABLE_IIC_1V2 ={
       CONNECT     = { IO = { {4,1}, },},
       DISCONNECT  = { IO = { {4,0}, },},
   },

   ENABLE_IIC_1V8 ={
       CONNECT     = { IO = { {5,1}, },},
       DISCONNECT  = { IO = { {5,0}, },},
   },

   ENABLE_IIC ={
       CONNECT     = { IO = { {4,1}, {5,1}, },},
       DISCONNECT  = { IO = { {4,0}, {5,1}, },},
   },

   ENABLE_STATUS_1V2 ={
       CONNECT     = { IO = { {8,1}, {9,0}, },},
       DISCONNECT  = { IO = { {8,0}, {9,0}, },},
   },

   ENABLE_STATUS_1V8 ={
       CONNECT     = { IO = { {8,0}, {9,1}, },},
       DISCONNECT  = { IO = { {8,0}, {9,0}, },},
   },

   ENABLE_STATUS_OD ={
       CONNECT     = { IO = { {10,1},  },},
       DISCONNECT  = { IO = { {10,0},  },},
   },

   ENABLE_IIC_G ={
       CONNECT     = { IO = { {6,1}, },},
       DISCONNECT  = { IO = { {6,0}, },},
   },

   SEL_IIC_G_1V2 ={
       CONNECT     = { IO = { {7,0}, },},
       DISCONNECT  = { IO = { {7,1}, },},
   },

   SEL_IIC_G_1V8 ={
       CONNECT     = { IO = { {7,1}, },},
       DISCONNECT  = { IO = { {7,0}, },},
   },
}

return HWIO
