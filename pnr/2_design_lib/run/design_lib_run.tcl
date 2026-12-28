#############################################################
# design_lib_run.tcl - Entry point (2_design_lib)
#############################################################
# Normally started by the Makefile:   cd pnr && make design_lib
# Manual run from inside pnr/2_design_lib/run/:
#   icc2_shell -f design_lib_run.tcl | tee design_lib.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/design_lib.tcl} err]} {
    puts "PNR_FLOW_ERROR: design_lib.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
