#############################################################
# pnr_setup.tcl - Shared settings for ALL P&R stages
#############################################################
# Every stage sources this file from <stage>/run/
# -> edit paths / names HERE only, not in each stage.
#############################################################

# -----------------------------------------------------------
# Design
# -----------------------------------------------------------
set design     "Transceiver"
set clk_name   "MASTER_CLK"   ;# clock name in the SYN team SDC (create_clock -name MASTER_CLK)
set rst_name   "rst_n"

# -----------------------------------------------------------
# Nangate 45nm / FreePDK45 kit
# -----------------------------------------------------------
set sc_dir    "/home/ICer/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12"
set lib_dir   "$sc_dir/lib/Front_End/Liberty/NLDM"

# The kit's FreePDK45_10m.tf has a syntax error in the via5 section
# (metal6 gets swallowed) -> use the fixed copy kept in pnr/common/
set tech_file "../../common/FreePDK45_10m_fixed.tf"

# Corners used in the project
set db_ss     "$lib_dir/NangateOpenCellLibrary_ss0p95v125c.db"   ;# setup (slow, hot)
set db_ff     "$lib_dir/NangateOpenCellLibrary_ff1p25vn40c.db"   ;# hold  (fast, cold)
set db_tt     "$lib_dir/NangateOpenCellLibrary_tt1p1v25c.db"     ;# typical / power (PrimeTime only)

# TODO: verify the exact LEF name on the VM:
#   find $sc_dir/lib/Back_End -name "*.lef"
set lef_file  "$sc_dir/lib/Back_End/lef/NangateOpenCellLibrary.macro.lef"

set tlup_max  "$sc_dir/tech/rcxt/FreePDK45_10m_Cmax.tlup"
set tlup_min  "$sc_dir/tech/rcxt/FreePDK45_10m_Cmin.tlup"
set tlup_map  "$sc_dir/tech/rcxt/FreePDK45_10m.map"

# -----------------------------------------------------------
# Hand-off from synthesis (ASIC_project/SYN/Results/)
# -----------------------------------------------------------
set syn_netlist "../../../SYN/Results/${design}_netlist.v"
set syn_sdc     "../../../SYN/Results/${design}_netlist.sdc"

# -----------------------------------------------------------
# Libraries produced by 1_ndm and 2_design_lib
# -----------------------------------------------------------
set ndm_name  "nangate45"
set ndm_dir   "../../1_ndm/ndm"
set dlib      "../../2_design_lib/results/${design}.dlib"

# -----------------------------------------------------------
# Metal stack (FreePDK45: metal1 .. metal10)
# -----------------------------------------------------------
set h_layers {metal1 metal3 metal5 metal7 metal9}
set v_layers {metal2 metal4 metal6 metal8 metal10}

# -----------------------------------------------------------
# Helpers used by stages 3..7
# -----------------------------------------------------------
# Open previous stage checkpoint and work on a fresh copy.
# -force: re-running a stage OVERWRITES its old block
# (no need to delete anything by hand).
proc open_stage {prev current} {
    global design dlib
    open_lib $dlib
    open_block ${design}_${prev}
    copy_block -force -from_block ${design}_${prev} -to_block ${design}_${current}.design
    current_block ${design}_${current}.design
}

# Save the checkpoint that the next stage opens (overwrites old one)
proc save_stage {current} {
    global design
    save_block -force -as ${design}_${current} ${design}.dlib:${design}_${current}.design
}

# Re-connect PG pins of every (new) cell
proc connect_pg {} {
    connect_pg_net -net VDD [get_pins -hierarchical */VDD]
    connect_pg_net -net VSS [get_pins -hierarchical */VSS]
}

# -----------------------------------------------------------
# GUI on/off (used by the Makefile)
# -----------------------------------------------------------
# make <stage>        -> batch: no GUI, the tool exits by itself
# make <stage> GUI=1  -> opens the GUI and stays open (type exit to continue)
proc gui_enabled {} {
    return [expr {[info exists ::env(GUI)] && $::env(GUI) eq "1"}]
}
proc gui_if_enabled {} {
    if {[gui_enabled]} { start_gui }
}
