set top_module Transceiver

set REPORTS_DIR Reports
file mkdir $REPORTS_DIR

#------------------------------------------------------------------------------
# Libraries
#------------------------------------------------------------------------------
set search_path "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM"

set SSLIB_HOT  "NangateOpenCellLibrary_ss0p95v125c.db"
set SSLIB_COLD "NangateOpenCellLibrary_ss0p95vn40c.db"
set TTLIB      "NangateOpenCellLibrary_tt1p1v25c.db"
set FFLIB_0C   "NangateOpenCellLibrary_ff1p25v0c.db"
set FFLIB_COLD "NangateOpenCellLibrary_ff1p25vn40c.db"
read_db $FFLIB_COLD

#------------------------------------------------------------------------------
# Corner 1: SS - 0.95V, 125C (slow)
#------------------------------------------------------------------------------
set link_path [list * $SSLIB_HOT]

read_verilog ../SYN/Results/Transceiver_netlist.v
current_design $top_module
link_design

read_sdc ../SYN/Results/Transceiver_netlist.sdc

set_operating_conditions -analysis_type single -library NangateOpenCellLibrary_ss0p95v125c slow
set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_ss0p95v125c
set_driving_cell -library NangateOpenCellLibrary_ss0p95v125c -lib_cell BUF_X2 -pin Z [get_ports {Tx_start Tx_data* Rx_link_in*}]

report_timing -max_paths 100 -delay_type max > $REPORTS_DIR/ss_125c_setup.rpt
report_timing -max_paths 100 -delay_type min > $REPORTS_DIR/ss_125c_hold.rpt
report_constraint -all_violators             > $REPORTS_DIR/ss_125c_constraints.rpt

#------------------------------------------------------------------------------
# Corner 2: SS - 0.95V, -40C (worst_low)
#------------------------------------------------------------------------------
remove_design -all
set link_path [list * $SSLIB_COLD]

read_verilog ../SYN/Results/Transceiver_netlist.v
current_design $top_module
link_design

read_sdc ../SYN/Results/Transceiver_netlist.sdc

set_operating_conditions -analysis_type single -library NangateOpenCellLibrary_ss0p95vn40c worst_low
set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_ss0p95vn40c
set_driving_cell -library NangateOpenCellLibrary_ss0p95vn40c -lib_cell BUF_X2 -pin Z [get_ports {Tx_start Tx_data* Rx_link_in*}]

report_timing -max_paths 100 -delay_type max > $REPORTS_DIR/ss_n40c_setup.rpt
report_timing -max_paths 100 -delay_type min > $REPORTS_DIR/ss_n40c_hold.rpt
report_constraint -all_violators             > $REPORTS_DIR/ss_n40c_constraints.rpt

#------------------------------------------------------------------------------
# Corner 3: TT - 1.1V, 25C (typical)
#------------------------------------------------------------------------------
remove_design -all
set link_path [list * $TTLIB]

read_verilog ../SYN/Results/Transceiver_netlist.v
current_design $top_module
link_design

read_sdc ../SYN/Results/Transceiver_netlist.sdc

set_operating_conditions -analysis_type single -library NangateOpenCellLibrary_tt1p1v25c typical
set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_tt1p1v25c
set_driving_cell -library NangateOpenCellLibrary_tt1p1v25c -lib_cell BUF_X2 -pin Z [get_ports {Tx_start Tx_data* Rx_link_in*}]

report_timing -max_paths 100 -delay_type max > $REPORTS_DIR/tt_25c_setup.rpt
report_timing -max_paths 100 -delay_type min > $REPORTS_DIR/tt_25c_hold.rpt
report_constraint -all_violators             > $REPORTS_DIR/tt_25c_constraints.rpt

#------------------------------------------------------------------------------
# Corner 4: FF - 1.25V, 0C (fast)
#------------------------------------------------------------------------------
remove_design -all
set link_path [list * $FFLIB_0C]

read_verilog ../SYN/Results/Transceiver_netlist.v
current_design $top_module
link_design

read_sdc ../SYN/Results/Transceiver_netlist.sdc

set_operating_conditions -analysis_type single -library NangateOpenCellLibrary_ff1p25v0c fast
set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_ff1p25v0c
set_driving_cell -library NangateOpenCellLibrary_ff1p25v0c -lib_cell BUF_X2 -pin Z [get_ports {Tx_start Tx_data* Rx_link_in*}]

report_timing -max_paths 100 -delay_type max > $REPORTS_DIR/ff_0c_setup.rpt
report_timing -max_paths 100 -delay_type min > $REPORTS_DIR/ff_0c_hold.rpt
report_constraint -all_violators             > $REPORTS_DIR/ff_0c_constraints.rpt

#------------------------------------------------------------------------------
# Corner 5: FF - 1.25V, -40C (low_temp)
#------------------------------------------------------------------------------
remove_design -all
set link_path [list * $FFLIB_COLD]

read_verilog ../SYN/Results/Transceiver_netlist.v
current_design $top_module
link_design

read_sdc ../SYN/Results/Transceiver_netlist.sdc

set_operating_conditions -analysis_type single -library NangateOpenCellLibrary_ff1p25vn40c low_temp
set_wire_load_model -name 1K_hvratio_1_1 -library NangateOpenCellLibrary_ff1p25vn40c
set_driving_cell -library NangateOpenCellLibrary_ff1p25vn40c -lib_cell BUF_X2 -pin Z [get_ports {Tx_start Tx_data* Rx_link_in*}]

report_timing -max_paths 100 -delay_type max > $REPORTS_DIR/ff_n40c_setup.rpt
report_timing -max_paths 100 -delay_type min > $REPORTS_DIR/ff_n40c_hold.rpt
report_constraint -all_violators             > $REPORTS_DIR/ff_n40c_constraints.rpt

#start_gui
exit
