# ==============================================================================
# Transceiver ASIC Flow Makefile (RTL Sim -> SYN -> FM -> STA -> GLS)
# Location: Auto_flow/Makefile
# ==============================================================================

SHELL := /bin/bash

# --- Project Root & Directories (relative to Auto_flow/) ---
PROJ_ROOT := ..
SIM_DIR   := $(PROJ_ROOT)/sim
SYN_DIR   := $(PROJ_ROOT)/SYN
FM_DIR    := $(PROJ_ROOT)/formality
STA_DIR   := $(PROJ_ROOT)/STA
GLS_DIR   := $(PROJ_ROOT)/GLS

# --- Scripts ---
SIM_DO     := run.do
SYN_SCRIPT := syn.tcl
FM_SCRIPT  := fm_script.tcl
STA_SCRIPT := sta.tcl
GLS_DO     := run_gls.do

# --- Logs (preserved by 'make clean') ---
SYN_LOG := dc_shell.log
FM_LOG  := fm_shell.log
STA_LOG := pt_shell.log
GLS_LOG := gls.log

.PHONY: all dirs rtl_sim syn fm sta gls \
        clean_sim clean_syn clean_fm clean_sta clean_gls clean clean_all help

help:
	@echo "=============================================================="
	@echo "  Transceiver ASIC Flow - Available Targets"
	@echo "=============================================================="
	@echo "  make all        : Run full flow (dirs -> rtl_sim -> syn -> fm -> sta -> gls -> clean)"
	@echo "  make dirs       : Create output & report directories"
	@echo "  make rtl_sim    : Run RTL simulation (ModelSim batch mode)"
	@echo "  make syn        : Run Synthesis (Design Compiler -> dc_shell.log)"
	@echo "  make fm         : Run Formal Verification (Formality -> fm_shell.log)"
	@echo "  make sta        : Run Multi-Corner STA (PrimeTime -> pt_shell.log)"
	@echo "  make gls        : Run Gate-Level Simulation (ModelSim batch mode)"
	@echo "  make clean      : Clean tool temp files ONLY (keeps Results, Reports & logs)"
	@echo "  make clean_all  : Clean temp files + Results, Reports & logs"
	@echo "=============================================================="

# --- Full Flow ---
all: dirs rtl_sim syn fm sta gls clean

# --- 1. Create Required Directories ---
dirs:
	@echo ">>> [DIRS] Creating project directories..."
	@mkdir -p $(SYN_DIR)/Results $(SYN_DIR)/Reports
	@mkdir -p $(FM_DIR)/Reports
	@mkdir -p $(STA_DIR)/Reports
	@mkdir -p $(GLS_DIR)

# --- 2. RTL Simulation ---
rtl_sim:
	@echo ">>> [RTL_SIM] Running RTL simulation in $(SIM_DIR)..."
	cd $(SIM_DIR) && vsim -c -do "do $(SIM_DO); quit -f"

# --- 3. Synthesis (Design Compiler) ---
syn: dirs
	@echo ">>> [SYN] Running Design Compiler ($(SYN_SCRIPT))..."
	@set -o pipefail; cd $(SYN_DIR) && dc_shell -f $(SYN_SCRIPT) | tee $(SYN_LOG)

# --- 4. Formal Verification (Formality) ---
fm: dirs
	@echo ">>> [FM] Running Formality ($(FM_SCRIPT))..."
	@set -o pipefail; cd $(FM_DIR) && fm_shell -f $(FM_SCRIPT) | tee $(FM_LOG)

# --- 5. Multi-Corner Static Timing Analysis (PrimeTime) ---
sta: dirs
	@echo ">>> [STA] Running Multi-Corner PrimeTime STA ($(STA_SCRIPT))..."
	@set -o pipefail; cd $(STA_DIR) && pt_shell -f $(STA_SCRIPT) | tee $(STA_LOG)

# --- 6. Gate-Level Simulation ---
gls: dirs
	@echo ">>> [GLS] Running Gate-Level Simulation with SDF in $(GLS_DIR)..."
	cd $(GLS_DIR) && vsim -c -do "do $(GLS_DO); quit -f"

# --- Clean Targets (Temp/Scratch files ONLY - keeps Results, Reports & Logs) ---
clean_sim:
	@echo ">>> [CLEAN] Cleaning RTL sim temp files..."
	rm -rf $(SIM_DIR)/work $(SIM_DIR)/transcript $(SIM_DIR)/vsim.wlf \
	       $(SIM_DIR)/modelsim.ini

clean_syn:
	@echo ">>> [CLEAN] Cleaning Synthesis temp files..."
	rm -rf $(SYN_DIR)/command.log $(SYN_DIR)/default.svf \
	       $(SYN_DIR)/filenames.log $(SYN_DIR)/WORK

clean_fm:
	@echo ">>> [CLEAN] Cleaning Formality temp files..."
	rm -rf $(FM_DIR)/fm_shell_command.log $(FM_DIR)/FM_WORK* \
	       $(FM_DIR)/formality*.lck $(FM_DIR)/formality_svf

clean_sta:
	@echo ">>> [CLEAN] Cleaning STA temp files..."
	rm -rf $(STA_DIR)/pt_shell_command.log $(STA_DIR)/command.log

clean_gls:
	@echo ">>> [CLEAN] Cleaning GLS temp files..."
	rm -rf $(GLS_DIR)/work $(GLS_DIR)/transcript $(GLS_DIR)/vsim.wlf \
	       $(GLS_DIR)/modelsim.ini

clean: clean_sim clean_syn clean_fm clean_sta clean_gls
	@echo ">>> [CLEAN] Temp files cleaned (Results, Reports & logs preserved)."

# --- Full Clean (Optional: removes generated Results, Reports & Logs) ---
clean_all: clean
	rm -rf $(SYN_DIR)/Results/* $(SYN_DIR)/Reports/* $(SYN_DIR)/$(SYN_LOG) \
	       $(FM_DIR)/Reports/* $(FM_DIR)/$(FM_LOG) \
	       $(STA_DIR)/Reports/* $(STA_DIR)/$(STA_LOG) \
	       $(GLS_DIR)/$(GLS_LOG)
	@echo ">>> [CLEAN_ALL] All generated outputs & logs cleaned."
