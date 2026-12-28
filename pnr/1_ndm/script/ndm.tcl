#############################################################
# ndm.tcl - NDM reference library from Nangate 45nm
#############################################################
# Inputs (from pnr_setup.tcl): tech_file, db_ss, lef_file
# Output: ../ndm/${ndm_name}_1.ndm (+ physical_only)
#############################################################

create_workspace -flow exploration -technology $tech_file $ndm_name

set_app_options -list {lib.workspace.save_design_views {true}}
set_app_options -list {lib.workspace.keep_all_physical_cells {true}}
set_app_options -list {lib.workspace.save_layout_views {true}}

# Logical/timing view (same .db used in synthesis)
read_db [list $db_ss $db_tt $db_ff ]

# Physical view (cell sizes, pins, blockages)
read_lef -merge_action Add $lef_file

# Nangate LEF marks FILLCELL as "CLASS CORE" (not CORE SPACER), so
# create_stdcell_fillers warned CHF-011 "not marked filler type"
# and left 1-site gaps. Mark them as fillers here (only settable
# in icc2_lm_shell, not in icc2_shell -> ATTR-25).
set_attribute [get_lib_cells */FILLCELL_X*] design_type filler

# Same problem with the tap cell: LEF says "CLASS core" -> mark it
# as a well tap so create_tap_cells / legalizer treat it correctly.
set_attribute [get_lib_cells */TAP] design_type well_tap

group_libs

sh rm -rf $ndm_dir
process_workspaces -force -directory $ndm_dir

gui_if_enabled   ;# opens the GUI only with: make <stage> GUI=1
