#############################################################
# sta_post_run.tcl - Entry point (8_signoff)
#############################################################
# Normally started by the Makefile:   cd pnr && make signoff
# Manual run from inside pnr/8_signoff/run/:
#   pt_shell -f sta_post_run.tcl | tee sta_post.log
#############################################################

source -echo -verbose ../../common/pnr_setup.tcl

# If the stage script stops on an error -> exit with code 1,
# so "make" stops here and does not run the next stages.
if {[catch {source -echo -verbose ../script/sta_post.tcl} err]} {
    puts "PNR_FLOW_ERROR: sta_post.tcl stopped: $err"
    if {![gui_enabled]} { exit 1 }
}

# Batch mode -> close the tool so the next stage can start.
if {![gui_enabled]} { exit 0 }
