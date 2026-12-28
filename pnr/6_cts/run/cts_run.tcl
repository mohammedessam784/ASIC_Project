#############################################################
# cts_run.tcl - Entry point (6_cts)
#############################################################
# Normally started by the Makefile:   cd pnr && make cts
# Manual run from inside pnr/6_cts/run/:
#   icc2_shell -f cts_run.tcl | tee cts.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/cts.tcl} err]} {
    puts "PNR_FLOW_ERROR: cts.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
