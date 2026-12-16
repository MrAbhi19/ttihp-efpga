SIM ?= icarus
FST ?= -fst
TOPLEVEL_LANG ?= verilog
SRC_DIR = $(PWD)/../src
MACROS_DIR = $(PWD)/../macros

PROJECT_SOURCES = \
	tt_um_ihp_efpga.v \
	eFPGA_top.v \
	eFPGA_Config.v \
	ConfigFSM.v \
	config_SPI.v \
	Frame_Data_Reg.v \
	Frame_Select.v \
	models_pack.v

# All behavioral tile/BEL models except eFPGA.v (to prevent duplicate eFPGA definitions)
TILE_MODELS = $(filter-out $(PWD)/sim_models/eFPGA.v, $(wildcard $(PWD)/sim_models/*.v))

ifneq ($(GATES),yes)

# RTL simulation:
SIM_BUILD = sim_build/rtl
VERILOG_SOURCES += $(addprefix $(SRC_DIR)/,$(PROJECT_SOURCES))
VERILOG_SOURCES += $(PWD)/sim_models/eFPGA.v
VERILOG_SOURCES += $(TILE_MODELS)

else

# Gate level simulation:
SIM_BUILD = sim_build/gl
COMPILE_ARGS += -DGL_TEST
COMPILE_ARGS += -DFUNCTIONAL
COMPILE_ARGS += -DSIM
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_io/verilog/sg13cmos5l_io.v
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/verilog/sg13cmos5l_udp.v
VERILOG_SOURCES += $(PDK_ROOT)/ihp-sg13cmos5l/libs.ref/sg13cmos5l_stdcell/verilog/sg13cmos5l_stdcell.v
VERILOG_SOURCES += $(PWD)/gate_level_netlist.v
VERILOG_SOURCES += $(MACROS_DIR)/eFPGA.nl.v
VERILOG_SOURCES += $(SRC_DIR)/models_pack.v
VERILOG_SOURCES += $(TILE_MODELS)

endif

COMPILE_ARGS += -I$(SRC_DIR)
VERILOG_SOURCES += $(PWD)/tb.v
TOPLEVEL = tb
COCOTB_TEST_MODULES = test

include $(shell cocotb-config --makefiles)/Makefile.sim
