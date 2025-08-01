TOPLEVEL_LANG := vhdl

SIM ?= ghdl
WAVES ?= 1

COCOTB_HDL_TIMEUNIT=1ns
COCOTB_HDL_TIMEPRECISION=1ps

RTL_DIR = ../rtl

DUT = fifo1
TOPLEVEL := $(DUT)
MODULE := test_$(DUT)
VHDL_SOURCES = \
	$(RTL_DIR)/$(DUT).vhd \
	$(RTL_DIR)/fifomem.vhd \
	$(RTL_DIR)/rptr_empty.vhd \
	$(RTL_DIR)/wptr_full.vhd \
	$(RTL_DIR)/sync_r2w.vhd \
	$(RTL_DIR)/sync_w2r.vhd

COCOTB_REDUCED_LOG_FMT = True

ifeq ($(WAVES), 1)
	SIM_ARGS += --vcd=$(MODULE).vcd
endif

include $(shell cocotb-config --makefiles)/Makefile.sim

.PHONY: cleanall
cleanall: clean
	rm -rf __pycache__
	rm -rf results.xml
