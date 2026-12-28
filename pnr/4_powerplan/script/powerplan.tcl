#############################################################
# powerplan.tcl - Rings (metal9/10) + Mesh (metal8 V, metal9 H, metal10 V) + Rails (metal1)
#############################################################

open_stage floorplan powerplan
gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1

remove_pg_via_master_rules -all
remove_pg_patterns -all
remove_pg_strategies -all
remove_pg_strategy_via_rules -all
remove_pg_regions -all

create_net -power  VDD
create_net -ground VSS
connect_pg

# -----------------------------------------------------------
# Core ring
# -----------------------------------------------------------
set ring_h metal9
set ring_v metal10
# Ring width: current is tiny (~0.2 mA at the FF corner), metal9/10
# min width 0.8, min spacing 0.8 -> 1 um rings are enough.
# (was 2 -> needed a bigger core_offset for nothing)
# If you change these, keep 3_floorplan core_offset >= 2*width+spacing+margin.
set ring_width   1
set ring_spacing 1

create_pg_ring_pattern ring_pattern \
    -horizontal_layer $ring_h -vertical_layer $ring_v \
    -horizontal_width $ring_width -vertical_width $ring_width \
    -horizontal_spacing $ring_spacing -vertical_spacing $ring_spacing

set_pg_strategy core_ring -core -pattern {{name: ring_pattern} {nets: "VSS VDD"}}
compile_pg -strategies core_ring

# -----------------------------------------------------------
# Mesh (straps) - pitch/offset computed from the CORE size
# -----------------------------------------------------------
# Instead of fixed numbers (which break when the utilization
# changes), split the core into N equal slots per direction.
# Each slot holds one VDD + one VSS strap (interleaving):
#   VDD at slot/4, VSS at 3*slot/4  -> symmetric, away from the ring.
#
# Why metal8 under metal10 (same pitch/offset, same nets):
# a metal1 rail that sits next to a horizontal metal9 strap of the
# OTHER net cannot get a via stack up to metal10 (the metal9 pad of
# the stack would short / violate spacing) -> rail floating.
# metal8 is BELOW metal9, so the stack 1->8 never touches metal9
# and every rail reaches a vertical strap.
# No metal7 strap on purpose: a horizontal metal7 strap would block
# the 1->8 stacks exactly like metal9 blocked the 1->10 stacks.
set target_pitch 10.0     ;# um - roughly one VDD/VSS pair every 10 um
set strap_width  1        ;# um (min width: metal8 0.4, metal9/10 0.8)

# Core bounding box from the site rows
set xs {} ; set ys {}
foreach_in_collection r [get_site_rows] {
    set b [get_attribute $r bbox]
    lappend xs [lindex $b 0 0] [lindex $b 1 0]
    lappend ys [lindex $b 0 1] [lindex $b 1 1]
}
set core_w [expr [tcl::mathfunc::max {*}$xs] - [tcl::mathfunc::min {*}$xs]]
set core_h [expr [tcl::mathfunc::max {*}$ys] - [tcl::mathfunc::min {*}$ys]]

# Round to the 0.01 um grid
proc snap {v} { return [expr round($v * 100.0) / 100.0] }

set nx [expr max(1, round($core_w / $target_pitch))]
set ny [expr max(1, round($core_h / $target_pitch))]
set pitch_v  [snap [expr $core_w / $nx]]
set pitch_h  [snap [expr $core_h / $ny]]
set offset_v [snap [expr $pitch_v / 4.0]]
set offset_h [snap [expr $pitch_h / 4.0]]

puts "Core = $core_w x $core_h um"
puts "Vertical   straps (metal8 + metal10): $nx pairs, pitch $pitch_v, offset $offset_v"
puts "Horizontal straps (metal9) : $ny pairs, pitch $pitch_h, offset $offset_h"

create_pg_mesh_pattern straps_vddvss -layers [list \
    [list [list horizontal_layer: metal9]  [list width: $strap_width] {spacing: interleaving} [list pitch: $pitch_h] [list offset: $offset_h] {trim: true}] \
    [list [list vertical_layer:   metal10] [list width: $strap_width] {spacing: interleaving} [list pitch: $pitch_v] [list offset: $offset_v] {trim: true}] \
    [list [list vertical_layer:   metal8]  [list width: $strap_width] {spacing: interleaving} [list pitch: $pitch_v] [list offset: $offset_v] {trim: true}] \
]

set_pg_strategy mesh_vddvss -core \
    -pattern {{pattern: straps_vddvss} {nets: VDD VSS}} \
    -extension {{stop: design_boundary_and_generate_pin}}
compile_pg -strategies mesh_vddvss

# -----------------------------------------------------------
# Std-cell rails (Nangate rail width = 0.17um)
# -----------------------------------------------------------
create_pg_std_cell_conn_pattern std_cell_rail -layers metal1 -rail_width 0.17
set_pg_strategy rails_m1 -core -pattern {{pattern: std_cell_rail} {nets: {VDD VSS}}}
compile_pg -strategies rails_m1

# -----------------------------------------------------------
# Checks + reports
# -----------------------------------------------------------
sh rm -rf ../results/reports
sh mkdir -p ../results/reports

check_pg_drc          > ../results/reports/pg_drc.rpt
check_pg_connectivity > ../results/reports/pg_connectivity.rpt
check_pg_missing_vias > ../results/reports/missing_via.rpt

save_stage powerplan
