source common.tcl
set_propagated_clock [all_clocks]
set_routing_layers -signal M2-M7 -clock M4-M7
set_global_routing_layer_adjustment M2-M7 0.25
global_route -verbose
estimate_parasitics -global_routing
puts "=== BEFORE REPAIR ==="
report_worst_slack -max
report_worst_slack -min
repair_timing -setup -setup_margin 30
detailed_placement
check_placement -verbose
global_connect
report_design_area
write_db $::env(OUT)/04d.odb
