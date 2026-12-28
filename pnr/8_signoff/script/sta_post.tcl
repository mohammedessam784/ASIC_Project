#############################################################
# sta_post.tcl - Post-layout multi-corner STA (PrimeTime)
#############################################################
# netlist + SDC + SPEF from 7_routing/results/outputs
#############################################################

set out          "../../7_routing/results/outputs"
set netlist_file "$out/${design}.v"
set cons_file    "$out/${design}.sdc"

# SPEF names depend on the ICC2 corner -> pick them by pattern
set spef_max [lindex [glob $out/*maxTLU*] 0]
set spef_min [lindex [glob $out/*minTLU*] 0]

sh rm -rf ../reports
sh mkdir -p ../reports

# Tag  DB  SPEF
# Only ONE .db is loaded per corner, so PrimeTime uses that
# library's own default operating conditions (no names needed).
set corners [list \
    SS_corner $db_ss $spef_max \
    TT_corner $db_tt $spef_max \
    FF_corner $db_ff $spef_min ]

set power_enable_analysis true

foreach {tag db_file spef} $corners {
    remove_design -all
    remove_lib -all

    set search_path  [list . $lib_dir]
    set link_library [list * $db_file]

    read_verilog $netlist_file
    current_design $design
    link_design

    # The SDC may contain DC's set_operating_conditions with other
    # library names -> an error on that line here is harmless.
    source $cons_file

    read_parasitics -format spef $spef
    set_propagated_clock [all_clocks]

    report_annotated_parasitics > ../reports/${tag}_annotation.rpt
    check_timing -verbose       > ../reports/${tag}_check_timing.rpt
    # With -max_paths > 1, PrimeTime reports only VIOLATING paths by
    # default (-slack_lesser_than 0) -> "No paths ..." when all is MET.
    # -slack_lesser_than 1000 -> always show the 10 worst paths, MET or not.
    report_timing -delay_type max -max_paths 10 -slack_lesser_than 1000 \
                  > ../reports/${tag}_setup.rpt
    report_timing -delay_type min -max_paths 10 -slack_lesser_than 1000 \
                  > ../reports/${tag}_hold.rpt
    report_power                > ../reports/${tag}_power.rpt
}

exit
