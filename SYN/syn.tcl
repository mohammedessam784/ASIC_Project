set top_module Transceiver

set RESULTS_DIR Results
set REPORTS_DIR Reports

set_svf $RESULTS_DIR/Transceiver.svf

set_app_var search_path "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM"
lappend search_path ../rtl

set SSLIB "NangateOpenCellLibrary_ss0p95v125c.db"
set TTLIB "NangateOpenCellLibrary_tt1p1v25c.db"
set FFLIB "NangateOpenCellLibrary_ff1p25vn40c.db"

set target_library [list $SSLIB $TTLIB $FFLIB]
set link_library [list * $SSLIB $TTLIB $FFLIB]


read_file -format sverilog {RX.sv TX.sv Transceiver.sv}

link

current_design $top_module


check_design  > $REPORTS_DIR/check_design.rpt

source ./cons.tcl
#source -echo -verbose ./cons.tcl

set_app_var power_cg_flatten true

compile_ultra -gate_clock 

write_file -format verilog -hierarchy -output $RESULTS_DIR/Transceiver_netlist.v
write_file -format ddc     -hierarchy -output $RESULTS_DIR/Transceiver_netlist.ddc
write_sdc                  -nosplit           $RESULTS_DIR/Transceiver_netlist.sdc
write_sdf                                     $RESULTS_DIR/Transceiver_netlist.sdf

report_area               -hierarchy                 > $REPORTS_DIR/area.rpt
report_power              -hierarchy                 > $REPORTS_DIR/power.rpt
report_reference          -hierarchy                 > $REPORTS_DIR/reference.rpt
report_clock_gating       -gated -ungated            > $REPORTS_DIR/clock_gating.rpt
report_timing -max_paths 100 -delay_type min         > $REPORTS_DIR/hold.rpt
report_timing -max_paths 100 -delay_type max         > $REPORTS_DIR/setup.rpt
report_clock  -attributes                            > $REPORTS_DIR/clocks.rpt
report_constraint -all_violators                     > $REPORTS_DIR/constraints.rpt

set_svf -off

exit
