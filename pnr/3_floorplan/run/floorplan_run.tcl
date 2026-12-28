#############################################################
# floorplan_run.tcl - Entry point (3_floorplan)
#############################################################
# Normally started by the Makefile:   cd pnr && make floorplan
# Manual run from inside pnr/3_floorplan/run/:
#   icc2_shell -f floorplan_run.tcl | tee floorplan.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/floorplan.tcl} err]} {
    puts "PNR_FLOW_ERROR: floorplan.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
