#############################################################
# ndm_run.tcl - Entry point (1_ndm)
#############################################################
# Normally started by the Makefile:   cd pnr && make ndm
# Manual run from inside pnr/1_ndm/run/:
#   icc2_lm_shell -f ndm_run.tcl | tee ndm.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/ndm.tcl} err]} {
    puts "PNR_FLOW_ERROR: ndm.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
