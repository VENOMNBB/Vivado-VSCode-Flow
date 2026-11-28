# ============================================================
# UNIVERSAL Vivado xsim Makefile for Verilog/SystemVerilog (Windows)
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
# Convention:
#   src/     - RTL design files (.v)
#   sim/     - testbench file(s) (.v)
#   scripts/ - schematic.tcl
# ============================================================

SRC_DIR  := src
SIM_DIR  := sim
SCRIPTS_DIR := scripts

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

XVLOG_FLAGS :=
XELAB_FLAGS := --debug typical --snapshot $(TOP)_snap
XSIM_FLAGS  := --runall -nolog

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

all: sim

sim: check-top compile elaborate run

simwave: sim wave

compile: check-top
	@echo ">>> TOP module  : $(TOP)"
	@echo ">>> RTL files   : $(RTL_FILES)"
	@echo ">>> TB file     : $(TB_FILES)"
	@echo ">>> Compiling..."
	xvlog $(XVLOG_FLAGS) $(ALL_FILES)

elaborate: check-top
	@echo ">>> Elaborating..."
	xelab $(XELAB_FLAGS) work.$(TOP)

run: check-top
	@echo ">>> Running Simulation..."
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