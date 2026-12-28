#############################################################
# powerplan_run.tcl - Entry point (4_powerplan)
#############################################################
# Normally started by the Makefile:   cd pnr && make powerplan
# Manual run from inside pnr/4_powerplan/run/:
#   icc2_shell -f powerplan_run.tcl | tee powerplan.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/powerplan.tcl} err]} {
    puts "PNR_FLOW_ERROR: powerplan.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
