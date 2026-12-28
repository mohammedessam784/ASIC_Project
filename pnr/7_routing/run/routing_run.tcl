#############################################################
# routing_run.tcl - Entry point (7_routing)
#############################################################
# Normally started by the Makefile:   cd pnr && make routing
# Manual run from inside pnr/7_routing/run/:
#   icc2_shell -f routing_run.tcl | tee routing.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/routing.tcl} err]} {
    puts "PNR_FLOW_ERROR: routing.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
