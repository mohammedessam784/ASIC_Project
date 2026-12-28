
set REPORTS_DIR Reports
file mkdir $REPORTS_DIR
###################################################################
########################### Variables #############################
###################################################################
set search_path "/home/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM"

set SSLIB "NangateOpenCellLibrary_ss0p95v125c.db"
set TTLIB "NangateOpenCellLibrary_tt1p1v25c.db"
set FFLIB "NangateOpenCellLibrary_ff1p25vn40c.db"

###################################################################
############################ Guidance #############################
###################################################################

# Synopsys setup variable
set synopsys_auto_setup true

# Formality Setup File
set_svf ../SYN/Results/Transceiver.svf

###################################################################
###################### Reference Container ########################
###################################################################

# Read Reference Design Verilog Files

read_sverilog -container Ref ../rtl/Transceiver.sv
read_sverilog -container Ref ../rtl/RX.sv
read_sverilog -container Ref ../rtl/TX.sv

# Read Reference technology libraries
read_db -container Ref [list $SSLIB $TTLIB $FFLIB]

# set the top Reference Design 
set_reference_design Transceiver
set_top Transceiver


###################################################################
#################### Implementation Container #####################
###################################################################

# Read Implementation Design Files
read_verilog -netlist -container Imp ../SYN/Results/Transceiver_netlist.v
# Read Implementation technology libraries
read_db -container Imp [list $SSLIB $TTLIB $FFLIB]
# set the top Implementation Design
set_implementation_design Transceiver
set_top Transceiver

###################### Matching Compare points ####################

match

######################### Run Verification ########################

set successful [verify]
if {!$successful} {
diagnose
analyze_points -failing
}

########################### Reporting ############################# 
report_passing_points    > $REPORTS_DIR/passing_points.rpt
report_failing_points    > $REPORTS_DIR/failing_points.rpt
report_aborted_points    > $REPORTS_DIR/aborted_points.rpt
report_unverified_points > $REPORTS_DIR/unverified_points.rpt
report_unmatched_points  > $REPORTS_DIR/unmatched_points.rpt

#start_gui
exit
