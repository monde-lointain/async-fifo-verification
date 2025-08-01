# SPDX-License-Identifier: MIT
#
# Copyright (c) 2025 FPGA Ninja, LLC
#
# Authors:
# - Alex Forencich
#

# FPGA settings
FPGA_PART = xc7a35tcpg236-1 
FPGA_TOP = fifo1
FPGA_ARCH = artix7

RTL_DIR = ../rtl
LIB_DIR = ../lib

# Files for synthesis
SYN_FILES = \
	$(RTL_DIR)/fifo1.vhd \
	$(RTL_DIR)/fifomem.vhd \
	$(RTL_DIR)/rptr_empty.vhd \
	$(RTL_DIR)/wptr_full.vhd \
	$(RTL_DIR)/sync_r2w.vhd \
	$(RTL_DIR)/sync_w2r.vhd

# XDC files
XDC_FILES = 

include ../common/vivado.mk
