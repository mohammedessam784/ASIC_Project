#!/bin/bash
#############################################################
# collect_reports.sh - called by "make reports" (from pnr/)
# Copies the key reports of every stage into pnr/summary/
# and writes the main numbers in pnr/summary/summary.txt
#############################################################
out=summary
rm -rf $out
mkdir -p $out

for d in 2_design_lib 3_floorplan 4_powerplan 5_placement 6_cts 7_routing; do
    [ -d $d/results/reports ] && mkdir -p $out/$d && cp $d/results/reports/*.rpt $out/$d/ 2>/dev/null
done
[ -d 8_signoff/reports ] && mkdir -p $out/8_signoff && cp 8_signoff/reports/*.rpt $out/8_signoff/

s=$out/summary.txt
show () {   # $1 title, $2 file, $3 grep pattern
    printf "%-34s" "$1"
    if [ -f "$2" ]; then
        r=$(grep -m1 -E "$3" "$2" | sed 's/^[ \t]*//')
        echo "${r:-(not found in $(basename $2))}"
    else
        echo "(no report: $2)"
    fi
}
{
echo "P&R summary - $(date)"
echo "==========================================================="
show "Floorplan utilization:"        3_floorplan/results/reports/utilization.rpt "Utilization Ratio"
show "Power plan PG DRC:"            4_powerplan/results/reports/pg_drc.rpt      "No errors|[Tt]otal|violation"
show "Placement setup slack:"        5_placement/results/reports/timing_setup.rpt "slack"
show "CTS setup slack:"              6_cts/results/reports/timing_setup.rpt      "slack"
show "CTS hold slack:"               6_cts/results/reports/timing_hold.rpt       "slack"
show "Routing DRC:"                  7_routing/results/reports/drc.rpt           "TOTAL VIOLATIONS|Total number of DRCs"
show "Routing LVS shorts:"           7_routing/results/reports/lvs.rpt           "short violations"
show "Routing LVS opens:"            7_routing/results/reports/lvs.rpt           "open nets"
show "Routing setup slack:"          7_routing/results/reports/timing_setup.rpt  "slack"
show "Routing hold slack:"           7_routing/results/reports/timing_hold.rpt   "slack"
show "Utilization (logic only):"     7_routing/results/reports/utilization.rpt   "Utilization Ratio"
show "Utilization (with fillers):"   7_routing/results/reports/utilization_with_fillers.rpt "Utilization Ratio"
for c in SS TT FF; do
show "Signoff $c setup slack:"       8_signoff/reports/${c}_corner_setup.rpt     "slack \\(|No paths"
show "Signoff $c hold slack:"        8_signoff/reports/${c}_corner_hold.rpt      "slack \\(|No paths"
show "Signoff $c total power:"       8_signoff/reports/${c}_corner_power.rpt     "Total Power"
done
echo
echo "Run errors found in logs (PNR_FLOW_ERROR):"
grep -l '^PNR_FLOW_ERROR' */run/*.log 2>/dev/null || echo "  none"
} > $s

cat $s
echo
echo "Reports copied to pnr/$out/"
