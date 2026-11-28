# ============================================================
# UNIVERSAL Vivado xsim Makefile for SystemVerilog + UVM (Windows)
# Usage:
#   make all       - same as 'make sim'
#   make sim       - compile + elaborate + run
#   make simwave   - sim + open waveform
#   make compile   - run xvlog only
#   make elaborate - run xelab only (requires compile first)
#   make run       - run xsim only (requires elaborate first)
#   make wave      - open last generated wave.vcd
#   make schematic - open RTL schematic in Vivado GUI
#   make clean     - delete all build artifacts
#
#	make <target> TOP=foo_tb RTL_TOP=foo   - manual override (use when multiple files exist in src/ or sim/)
#	make sim UVM=1                         - enable UVM support for this run
#	make run UVM=1 UVM_TEST=my_test        - run a specific UVM test class
#	make run UVM=1 UVM_VERBOSITY=UVM_HIGH  - override UVM verbosity at runtime
#
# By default UVM is OFF (plain SV/Verilog sim). Pass UVM=1 on any target
# to turn it on for that invocation.
#
# TOP     = testbench module name (top for simulation)
# RTL_TOP = design module name (top for schematic)
#
# Always name the file name and module name same for both testbench and RTL files.
#
# Auto-detection rule:
#   TOP     <- single file in sim/  (errors if 0 or >1 files found)
#   RTL_TOP <- single file in src/  (errors if 0 or >1 files found)
#
# Mixed .v / .sv files are both supported — xvlog auto-detects the
# language from each file's extension, so no --sv flag is needed.
#
# UVM support:
#   Uses the precompiled UVM library that ships with Vivado (xsim), so no
#   separate UVM source compile is needed — only the -L uvm link at elaborate
#   time and an include path so `include "uvm_macros.svh"` resolves.
#   Requires XILINX_VIVADO to be set (it's set automatically when you run
#   Vivado's settings64.bat/settings.bat, e.g. from the Vivado Tcl shell or
#   after `call C:\Xilinx\Vivado\<ver>\settings64.bat`). If it isn't set,
#   this Makefile derives it from the `vivado` executable on PATH.
#
# Convention:
#   src/     - RTL design files (.v/.sv)
#   sim/     - testbench file(s) (.v/.sv), including UVM test/env/agent files
#   scripts/ - schematic.tcl
# ============================================================

SRC_DIR  := src
SIM_DIR  := sim
SCRIPTS_DIR := scripts

# --- UVM configuration ---
UVM         ?= 0
UVM_VERSION ?= uvm-1.2
UVM_TEST       ?=
UVM_VERBOSITY  ?= UVM_MEDIUM

# Resolve XILINX_VIVADO if not already set in the environment (Windows).
ifeq ($(UVM),1)
  ifndef XILINX_VIVADO
    VIVADO_BIN := $(shell where vivado 2>nul)
    XILINX_VIVADO := $(subst \bin\vivado.bat,,$(subst /,\,$(firstword $(VIVADO_BIN))))
  endif
  UVM_HOME := $(subst \,/,$(XILINX_VIVADO))/data/system_verilog/$(UVM_VERSION)
  UVM_INC  := $(UVM_HOME)/src
endif

RTL_FILES := $(wildcard $(SRC_DIR)/*.v) $(wildcard $(SRC_DIR)/*.sv)
TB_FILES  := $(wildcard $(SIM_DIR)/*.v) $(wildcard $(SIM_DIR)/*.sv)
ALL_FILES := $(RTL_FILES) $(TB_FILES)

# --- Auto-detect TOP (testbench) ---
ifndef TOP
  ifeq ($(words $(TB_FILES)),1)
    TOP := $(basename $(notdir $(TB_FILES)))
  endif
endif

# --- Auto-detect RTL_TOP (design top) ---
ifndef RTL_TOP
  ifeq ($(words $(RTL_FILES)),1)
    RTL_TOP := $(basename $(notdir $(RTL_FILES)))
  endif
endif

XVLOG_FLAGS := -sv
XELAB_FLAGS := --debug typical --snapshot $(TOP)_snap
XSIM_FLAGS  := --runall -nolog

ifeq ($(UVM),1)
  XVLOG_FLAGS += -i "$(UVM_INC)"
  XELAB_FLAGS += -L uvm
  ifneq ($(strip $(UVM_TEST)),)
    XSIM_FLAGS += --testplusarg UVM_TESTNAME=$(UVM_TEST)
  endif
  XSIM_FLAGS += --testplusarg UVM_VERBOSITY=$(UVM_VERBOSITY)
endif

# ============================================================

.PHONY: all sim compile elaborate run clean wave simwave schematic

check-top:
ifndef TOP
	$(error TOP not set and could not be auto-detected (0 or 2+ files in $(SIM_DIR)/). Usage: make <target> TOP=<testbench_module_name>)
endif

check-rtl-top:
ifndef RTL_TOP
	$(error RTL_TOP not set and could not be auto-detected (0 or 2+ files in $(SRC_DIR)/). Usage: make <target> RTL_TOP=<design_top_module_name>)
endif

check-uvm:
ifeq ($(UVM),1)
ifndef XILINX_VIVADO
	$(error Could not resolve XILINX_VIVADO. Run Vivado's settings64.bat first, or pass XILINX_VIVADO=<path-to-Vivado-install> explicitly, or use UVM=0 to disable UVM)
endif
endif

all: sim

sim: check-top check-uvm compile elaborate run

simwave: sim wave

compile: check-top check-uvm
	@echo ">>> TOP module  : $(TOP)"
	@echo ">>> RTL files   : $(RTL_FILES)"
	@echo ">>> TB file     : $(TB_FILES)"
ifeq ($(UVM),1)
	@echo ">>> UVM enabled : $(UVM_VERSION) ($(UVM_HOME))"
endif
	@echo ">>> Compiling..."
	xvlog $(XVLOG_FLAGS) $(ALL_FILES)

elaborate: check-top check-uvm
	@echo ">>> Elaborating..."
	xelab $(XELAB_FLAGS) work.$(TOP)

run: check-top
	@echo ">>> Running Simulation..."
ifeq ($(UVM),1)
	@echo ">>> UVM_TESTNAME  : $(if $(strip $(UVM_TEST)),$(UVM_TEST),<from testbench/plusarg default>)"
	@echo ">>> UVM_VERBOSITY : $(UVM_VERBOSITY)"
endif
	xsim $(TOP)_snap $(XSIM_FLAGS)

wave:
	@echo ">>> Opening waveform..."
	@for /f "delims=" %%F in ('dir /b /o-d *.vcd 2^>nul') do (code "%%F" & exit /b 0)
	@echo No .vcd file found in current directory.

schematic: check-rtl-top 
	@echo ">>> RTL files for schematic : $(RTL_FILES)"
	@echo ">>> Top module for schematic: $(RTL_TOP)"
	@echo ">>> Opening RTL schematic in Vivado..."
	vivado -mode gui -source $(SCRIPTS_DIR)/schematic.tcl -tclargs $(RTL_TOP) $(RTL_FILES)

clean:
	@echo ">>> Cleaning build artifacts..."
	-rd /s /q xsim.dir 2>nul
	-rd /s /q .Xil 2>nul
	-del /q *.log *.jou *.pb *.wdb *.xml *.vcd *.str *.txt 2>nul
	@echo "Done."