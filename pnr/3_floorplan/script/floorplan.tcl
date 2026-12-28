#############################################################
# floorplan.tcl
#############################################################

open_stage dlib floorplan
gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1

# -----------------------------------------------------------
# Routing directions + site
# -----------------------------------------------------------
set_attribute [get_layers $h_layers] routing_direction horizontal
set_attribute [get_layers $v_layers] routing_direction vertical

set site [get_site_defs]
set_attribute $site is_default true
set_attribute $site symmetry y

# -----------------------------------------------------------
# Core
# -----------------------------------------------------------
# Project asks to MAXIMIZE utilization -> start at 0.6, then
# raise (0.7, 0.75 ...) until placement/routing congestion or
# timing breaks.
# 0.7 FAILED with the SYN team netlist (1.76 ns, hold unc 0.1):
# CTS/CCD reached 0.89 effective utilization -> LGL-055
# (22 cells could not be legalized). Back to 0.6.
set core_util   0.7
# core_offset = space for the core rings (4_powerplan) + margin:
#   rings = VSS 1 + spacing 1 + VDD 1 = 3 um, + 2 um margin -> 5
# (was 8 with 2 um rings: core was only ~1/4 of the die area)
set core_offset 5

initialize_floorplan \
    -control_type core \
    -core_utilization $core_util \
    -shape R \
    -side_ratio {1 1} \
    -core_offset $core_offset \
    -flip_first_row true

place_pins -ports [get_ports *]

# -----------------------------------------------------------
# Reports
# -----------------------------------------------------------
sh rm -rf ../results/reports
sh mkdir -p ../results/reports

report_utilization      > ../results/reports/utilization.rpt
report_qor              > ../results/reports/qor.rpt
get_placement_blockages > ../results/reports/blockages.rpt

save_stage floorplan
