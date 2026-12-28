#############################################################
# cts.tcl
#############################################################

open_stage placement cts
gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1
set_host_options -max_core 4

sh rm -rf ../results
sh mkdir -p ../results/reports
report_qor -summary > ../results/reports/qor_pre_cts.rpt

set_ignored_layers -min_routing_layer metal2 -max_routing_layer metal8

# -----------------------------------------------------------
# Cells allowed for CTS / hold fixing (Nangate names)
# -----------------------------------------------------------
set_lib_cell_purpose -exclude cts  [get_lib_cells */*]
set_lib_cell_purpose -exclude hold [get_lib_cells */*]

set_lib_cell_purpose -include cts  [get_lib_cells {*/CLKBUF_X2 */CLKBUF_X3 */BUF_X2 */BUF_X4 */BUF_X8 */INV_X2 */INV_X4 */INV_X8}]
# Nangate has no delay cells -> small buffers fix hold
set_lib_cell_purpose -include hold [get_lib_cells {*/BUF_X1 */BUF_X2 */CLKBUF_X1}]

# -----------------------------------------------------------
# NDR (2x width, 2x spacing) + layers per net type
# -----------------------------------------------------------
create_routing_rule clk_ndr -multiplier_spacing 2 -multiplier_width 2

set_clock_routing_rules -net_type root     -clocks $clk_name -rule clk_ndr -min_routing_layer metal6 -max_routing_layer metal7
set_clock_routing_rules -net_type internal -clocks $clk_name -rule clk_ndr -min_routing_layer metal3 -max_routing_layer metal6
set_clock_routing_rules -net_type sink     -clocks $clk_name -default_rule -min_routing_layer metal2 -max_routing_layer metal3

# -----------------------------------------------------------
# Remove ideal-clock settings, set targets
# -----------------------------------------------------------
remove_ideal_network -all
remove_clock_latency [all_clocks]
remove_propagated_clocks [all_clocks]
remove_clock_tree_options -all -target_skew -target_latency

# Sized for THIS design: 45nm, period 2.2 ns, ~17 clock sinks.
#  - clock transition ~5-10% of the period -> 0.15 ns (sharp edges)
#  - no max_capacitance override: the library's own per-pin limits apply
#  - target skew (what timing cares about) instead of a target latency;
#    with ~17 sinks the tree is tiny, so latency stays small anyway
set_max_transition 0.15 -clock_path [get_clocks $clk_name]
set_clock_tree_options -clocks $clk_name -target_skew 0.05

# Post-CTS clock uncertainty
# The SYN SDC has setup uncertainty 0.2 (named CLK_SETUP_SKEW) and hold
# 0.1: estimates of the clock-tree SKEW for an ideal clock. From here on
# the real skew/latency come from the built tree (propagated clock), so
# keeping 0.2 would count the skew twice (first try: CTS WNS -0.165 ns on
# 17 paths -> optimizer filled the core -> LGL-055).
# ASSUMPTION: keep only a jitter margin after CTS.
# Stored in the block -> routing and its written SDC (signoff) use it too.
set_clock_uncertainty -setup 0.05 [get_clocks $clk_name]
set_clock_uncertainty -hold  0.05 [get_clocks $clk_name]

# -----------------------------------------------------------
# Options
# -----------------------------------------------------------
set_app_options -list {time.si_enable_analysis {true}}
set_app_options -list {time.enable_si_timing_windows {true}}
set_app_options -list {time.remove_clock_reconvergence_pessimism {true}}
set_app_options -list {cts.common.max_fanout {10}}
set_app_options -list {cts.compile.enable_global_route {true}}
set_app_options -list {clock_opt.flow.enable_ccd {true}}
set_app_options -list {clock_opt.hold.effort {high}}
set_app_options -list {cts.common.user_instance_name_prefix {CTS_}}
set_app_options -list {opt.common.user_instance_name_prefix {OPT_}}

report_clock_settings

# build_clock -> route_clock -> final_opt (setup + HOLD fixing)
clock_opt

# IO clock latency = 0
# clock_opt sets IO latency as min/max (-min 0.027 -max 0.230). ICC2 uses
# it on the PORT side of IO paths, but PrimeTime (propagated clock) uses 0
# there. When the two tools disagree, route_opt optimizes the wrong paths:
#  - min/max  : ICC2 -0.02 on input->output paths, PrimeTime MET
#  - one 0.16 : ICC2 MET, PrimeTime -0.04 on flop->output paths
# 0 matches PrimeTime and the SYN SDC (set_clock_latency 0 = the external
# clock has no latency). ASSUMPTION documented in the report.
set_clock_latency 0 [get_clocks $clk_name]
# set_clock_latency on a propagated clock turns it back to IDEAL (zero
# skew, no tree delay) for ALL paths -> route_opt optimized with a fake
# clock (ICC2 +0.19 vs PrimeTime -0.04 on flop->output). Re-propagate it
# from its source port, exactly like ICC2's own write_sdc does:
# flops see the real tree, only IO paths use the latency above.
set_propagated_clock [get_attribute [get_clocks $clk_name] sources]

puts "CTS_ cells: [sizeof_collection [get_cells -quiet CTS_*]]"
puts "OPT_ cells: [sizeof_collection [get_cells -quiet OPT_*]]"

connect_pg

# -----------------------------------------------------------
# Reports
# -----------------------------------------------------------
report_qor -summary                   > ../results/reports/qor_post_cts.rpt
report_clock_qor                      > ../results/reports/clock_qor.rpt
report_timing -delay max -max_paths 5 > ../results/reports/timing_setup.rpt
report_timing -delay min -max_paths 5 > ../results/reports/timing_hold.rpt
check_routes -drc true                > ../results/reports/clock_routes_drc.rpt
check_pg_drc                          > ../results/reports/pg_drc.rpt

save_stage cts
