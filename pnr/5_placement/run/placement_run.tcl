#############################################################
# placement_run.tcl - Entry point (5_placement)
#############################################################
# Normally started by the Makefile:   cd pnr && make placement
# Manual run from inside pnr/5_placement/run/:
#   icc2_shell -f placement_run.tcl | tee placement.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/placement.tcl} err]} {
    puts "PNR_FLOW_ERROR: placement.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
