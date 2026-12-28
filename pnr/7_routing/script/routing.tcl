#############################################################
# routing.tcl - route_opt + fillers + outputs
#############################################################

open_stage cts routing
gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1
set_host_options -max_core 4

check_routability
check_design -checks pre_route_stage

set_ignored_layers -min_routing_layer metal2 -max_routing_layer metal8

set_app_options -list {route.detail.eco_max_number_of_iterations {10}}
set_app_options -list {opt.common.user_instance_name_prefix {ROUTE_}}

# -----------------------------------------------------------
# Route + post-route optimization
# -----------------------------------------------------------
route_auto
route_opt
connect_pg

check_routes
check_lvs -max_errors 0

# -----------------------------------------------------------
# DCAP (only if the library has them - Nangate probably not)
# -----------------------------------------------------------
set dcap [get_lib_cells -quiet */*DCAP*]
if {[sizeof_collection $dcap] > 0} {
    create_stdcell_fillers -lib_cells $dcap -utilization 30 -prefix "DCAP_" -post_eco
    connect_pg
    route_eco
}

# -----------------------------------------------------------
# Fillers (largest -> smallest)
# -----------------------------------------------------------
# Same recipe as the ITI flow (SHFILL): allow the fillers, then
# large -> small, and force 100% fill with no 1-site leftovers.
set_attribute [get_lib_cells */FILLCELL*] dont_touch false
set_attribute [get_lib_cells */FILLCELL*] dont_use   false

foreach f {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4} {
    create_stdcell_fillers -lib_cells [get_lib_cells */$f] -prefix "FILLER_${f}_" \
                           -post_eco -continue_on_error
}
foreach f {FILLCELL_X2 FILLCELL_X1} {
    create_stdcell_fillers -lib_cells [get_lib_cells */$f] -prefix "FILLER_${f}_" \
                           -utilization 100 -rules no_1x \
                           -post_eco -continue_on_error
}
puts "Fillers inserted: [sizeof_collection [get_cells -quiet -filter {ref_name=~*FILLCELL*}]]"

# -----------------------------------------------------------
# Manual fill of the leftover 1-site gaps
# -----------------------------------------------------------
# create_stdcell_fillers leaves some 1-site gaps unfilled
# (Nangate FILLCELL is not marked as filler type -> CHF-011),
# even though check_legality says a FILLCELL_X1 is legal there.
# So: walk every row, find the empty sites between cells,
# and place FILLCELL_X1 there ourselves.
#  - A cell belongs to a row if its CENTER y is inside the row
#    (cell bbox is 0.085 taller than the row because of the rails).
#  - Orientation alternates per row: first row FS (flip_first_row), then N.
set mf_sw 0.19
set mf_n  0
set mf_ys {}
foreach_in_collection r [get_site_rows] { lappend mf_ys [lindex [get_attribute $r bbox] 0 1] }
set mf_y0   [tcl::mathfunc::min {*}$mf_ys]
set mf_leaf [get_cells -hierarchical -filter "is_hierarchical==false"]
set mf_x1   [get_lib_cells */FILLCELL_X1]

proc mf_put {x y orient} {
    global mf_n mf_x1
    set c [create_cell MFILL_$mf_n $mf_x1]
    set_cell_location -coordinates [list $x $y] -orientation $orient $c
    incr mf_n
}

foreach_in_collection r [get_site_rows] {
    set rb  [get_attribute $r bbox]
    set rx0 [lindex $rb 0 0] ; set ry  [lindex $rb 0 1]
    set rx1 [lindex $rb 1 0] ; set ry1 [lindex $rb 1 1]
    set orient [expr {(round(($ry - $mf_y0) / 1.4) % 2 == 0) ? "FS" : "N"}]
    set occ {}
    foreach_in_collection c $mf_leaf {
        set cb [get_attribute $c bbox]
        set cy [expr {([lindex $cb 0 1] + [lindex $cb 1 1]) / 2.0}]
        if {$cy > $ry && $cy < $ry1} { lappend occ [list [lindex $cb 0 0] [lindex $cb 1 0]] }
    }
    set x $rx0
    foreach iv [lsort -real -index 0 $occ] {
        while {$x + $mf_sw <= [lindex $iv 0] + 0.001} { mf_put $x $ry $orient ; set x [expr {$x + $mf_sw}] }
        if {[lindex $iv 1] > $x} { set x [lindex $iv 1] }
    }
    while {$x + $mf_sw <= $rx1 + 0.001} { mf_put $x $ry $orient ; set x [expr {$x + $mf_sw}] }
}
puts "Manual 1-site fillers added: $mf_n"
puts "Total fillers: [sizeof_collection [get_cells -quiet -filter {ref_name=~*FILLCELL*}]]"

connect_pg
route_eco

# -----------------------------------------------------------
# Reports
# -----------------------------------------------------------
sh rm -rf ../results
sh mkdir -p ../results/reports ../results/outputs

check_pg_drc                     > ../results/reports/pg_drc.rpt
check_pg_connectivity            > ../results/reports/pg_connectivity.rpt
check_routes -drc true           > ../results/reports/drc.rpt
check_lvs -max_errors 0          > ../results/reports/lvs.rpt
check_legality                   > ../results/reports/legality.rpt
report_timing -delay max         > ../results/reports/timing_setup.rpt
report_timing -delay min         > ../results/reports/timing_hold.rpt
report_constraint -all_violators > ../results/reports/violations.rpt
report_qor -summary              > ../results/reports/qor.rpt
report_utilization               > ../results/reports/utilization.rpt
# Default report ignores physical-only cells (fillers) -> ~0.82.
# This config counts them -> row fill should be 1.0000.
create_utilization_configuration fill_util -capacity site_row \
        -include {physical_only_cells} -force
report_utilization -config fill_util -verbose > ../results/reports/utilization_with_fillers.rpt
report_design -all               > ../results/reports/design.rpt

# -----------------------------------------------------------
# Outputs
# -----------------------------------------------------------
write_parasitics -output ../results/outputs/${design}.spef
write_def                ../results/outputs/${design}.def
write_sdc -output        ../results/outputs/${design}.sdc
write_gds                ../results/outputs/${design}.gds
# Full netlist (PG + fillers) - for LVS
write_verilog -include {all} ../results/outputs/${design}_pg.v
# Clean netlist (no PG, no physical-only cells) - for PrimeTime / GLS
write_verilog -exclude {pg_objects physical_only_cells} ../results/outputs/${design}.v

save_stage routing
