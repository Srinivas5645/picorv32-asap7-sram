source common.tcl
global_placement -density 0.60
estimate_parasitics -placement
set_max_transition 160 [current_design]
repair_design -cap_margin 20
repair_timing -setup
detailed_placement
check_placement -verbose
estimate_parasitics -placement
report_worst_slack -max
report_design_area
write_db $::env(OUT)/03.odb
