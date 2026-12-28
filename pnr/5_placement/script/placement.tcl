#############################################################
# placement.tcl
#############################################################

open_stage powerplan placement
gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1

# -----------------------------------------------------------
# Pre-placement checks
# -----------------------------------------------------------
check_pg_connectivity -check_std_cell_pin none
check_pg_drc -ignore_std_cells
check_pg_missing_vias
check_design -checks pre_placement_stage

# -----------------------------------------------------------
# Options
# -----------------------------------------------------------
# (no place.coarse.max_density here: the project wants HIGH utilization)
set_app_options -list {place.coarse.continue_on_missing_scandef {true}}
set_app_options -list {place.coarse.detect_detours {true}}
set_app_options -list {place.legalize.enable_advanced_legalizer {true}}

set_app_options -list {opt.common.max_fanout {10}}
set_app_options -list {opt.tie_cell.max_fanout {2}}
set_app_options -list {opt.common.user_instance_name_prefix {PLACE_}}

# Nangate tie cells are LOGIC0_X1 / LOGIC1_X1

set_attribute [get_lib_cells */LOGIC*] dont_touch false
set_attribute [get_lib_cells */LOGIC*] dont_use   false

# -----------------------------------------------------------
# No 1-site gaps between cells
# -----------------------------------------------------------
# FILLCELL_X1 is rejected in a 1-site gap, which leaves holes in
# the rows after filler insertion (routing.log: "Unable to fill gap").
# Forbid that spacing from the start, so every gap is >= 2 sites
# and the fillers can close every row. The rule is saved in the
# block, so CTS and routing keep obeying it.
# DISABLED: tried it, it made things worse (20 -> 75 unfilled gaps,
# only 11 fillers inserted). Kept here for reference.
# set_placement_spacing_label -name ALL -side both -lib_cells [get_lib_cells */*]
# set_placement_spacing_rule  -labels {ALL ALL} {1 1}

# Reset becomes a real (buffered) net
remove_ideal_network [get_ports $rst_name]
report_net_fanout -threshold 20

# -----------------------------------------------------------
# Tap cells (before placement)
# -----------------------------------------------------------
# Nangate "TAP": 0.38 x 1.4 (2 sites), well/substrate tie.
# Placed first as a fixed array, so every std cell placed later
# is close enough to a tap.
# ASSUMPTION: FreePDK45 gives no tap-distance rule -> 10 um used
# (core ~18 um wide -> ~2 taps per row).
set tap_distance 10
create_tap_cells -lib_cell [get_lib_cells */TAP] -distance $tap_distance \
                 -pattern every_row -prefix TAP -skip_fixed_cells
puts "TAP cells inserted: [sizeof_collection [get_cells -quiet -filter {ref_name==TAP}]]"
connect_pg

# -----------------------------------------------------------
# Place + optimize
# -----------------------------------------------------------
place_opt
legalize_placement -incremental
puts "PLACE_ cells added: [sizeof_collection [get_cells -quiet PLACE_*]]"

# -----------------------------------------------------------
# Spare cells (optional - costs area; the project wants min area)
# -----------------------------------------------------------
# OFF: at ~77% utilization + the no-1-site-gap rule, the two DFF_X1
# spares had no legal location (LGL-055). Spares are not required by
# the project. To turn them back on, set 1 and lower core_util in
# 3_floorplan (e.g. 0.55), then re-run from 3_floorplan.
set use_spares 0
if {$use_spares} {
    add_spare_cells \
        -num_cells {NAND2_X1 2  NOR2_X1 2  INV_X1 2  DFF_X1 2} \
        -cell_name SpareCell \
        -random_distribution \
        -input_pin_connect_type tie_low

    set spare_cells [get_cells *SpareCell*]
    spread_spare_cells -cells $spare_cells
    place_eco_cells -cells $spare_cells -legalize_only
    set_dont_touch $spare_cells

    add_tie_cells -objects $spare_cells \
        -tie_low_lib_cells  [get_lib_cells */LOGIC0*] \
        -tie_high_lib_cells [get_lib_cells */LOGIC1*]
    legalize_placement -incremental
}

connect_pg

# -----------------------------------------------------------
# Reports + outputs
# -----------------------------------------------------------
sh rm -rf ../results
sh mkdir -p ../results/reports

report_qor                            > ../results/reports/qor.rpt
report_timing -delay max -max_paths 5 > ../results/reports/timing_setup.rpt
report_utilization                    > ../results/reports/utilization.rpt
report_congestion                     > ../results/reports/congestion.rpt
check_legality                        > ../results/reports/legality.rpt
check_pg_drc                          > ../results/reports/pg_drc.rpt
check_pg_connectivity                 > ../results/reports/pg_connectivity.rpt

write_def ../results/${design}.def
write_verilog -include {all} ../results/${design}.v

save_stage placement
