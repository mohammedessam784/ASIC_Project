#############################################################
# design_lib.tcl - ICC2 design library + netlist + SDC + TLU+
#############################################################

sh rm -rf ../results
sh mkdir -p ../results

# -----------------------------------------------------------
# 1. Reference NDMs from 1_ndm
#    NangateOpenCellLibrary_c.ndm  -> cells with timing (SS/TT/FF) + layout
#    nangate45_physical_only.ndm   -> LEF-only cells (no .db)
#    Both are linked so no physical-only cell (filler/tap) is missing.
# -----------------------------------------------------------
set ref_ndm [glob ${ndm_dir}/*.ndm]
puts "Reference NDMs: $ref_ndm"

# -----------------------------------------------------------
# 2. Create design library
# -----------------------------------------------------------
create_lib -technology $tech_file -ref_libs $ref_ndm ../results/${design}.dlib

# -----------------------------------------------------------
# 3. Netlist + constraints from synthesis
# -----------------------------------------------------------
read_verilog -top $design $syn_netlist
read_sdc $syn_sdc
# NOTE: the DC SDC contains set_operating_conditions with the
# Nangate .db library names - errors on that line are harmless.

# -----------------------------------------------------------
# 4. Parasitic technology (TLU+)
# -----------------------------------------------------------
read_parasitic_tech -layermap $tlup_map -tlup $tlup_max -name maxTLU
read_parasitic_tech -layermap $tlup_map -tlup $tlup_min -name minTLU

set_parasitic_parameters -late_spec maxTLU -early_spec minTLU

# -----------------------------------------------------------
# 5. Checks + save
# -----------------------------------------------------------
sh mkdir -p ../results/reports
check_netlist                > ../results/reports/check_netlist.rpt
report_pvt                   > ../results/reports/pvt.rpt     ;# which PVT for late/early
report_timing -delay max     > ../results/reports/timing_setup.rpt
report_timing -delay min     > ../results/reports/timing_hold.rpt

save_block -as ${design}_dlib ../results/${design}.dlib:${design}.design

gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1
