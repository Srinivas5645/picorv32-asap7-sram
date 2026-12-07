source common.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal M2-M7 -clock M4-M7
set_global_routing_layer_adjustment M2-M7 0.25
global_route
estimate_parasitics -global_routing
report_checks -path_delay min
repair_timing -hold -hold_margin 10
detailed_placement
check_placement -verbose
global_connect
report_design_area
write_db $::env(OUT)/04e.odb
