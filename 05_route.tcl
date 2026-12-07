source common.tcl
set_propagated_clock [all_clocks]
set_thread_count [exec nproc]
set_routing_layers -signal M2-M7 -clock M4-M7
set_global_routing_layer_adjustment M2-M7 0.25
global_route -guide_file $::env(OUT)/route.guide -verbose
detailed_route -output_drc $::env(OUT)/05_route_drc.rpt
filler_placement {DECAPx10_ASAP7_75t_R DECAPx6_ASAP7_75t_R DECAPx4_ASAP7_75t_R
  DECAPx2_ASAP7_75t_R DECAPx1_ASAP7_75t_R FILLER_ASAP7_75t_R FILLERxp5_ASAP7_75t_R}
global_connect
check_placement -verbose
report_design_area
write_db $::env(OUT)/05.odb
write_verilog $::env(OUT)/05_route.v
