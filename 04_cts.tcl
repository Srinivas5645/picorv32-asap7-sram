source common.tcl
set bufs {BUFx8_ASAP7_75t_R BUFx4_ASAP7_75t_R}
clock_tree_synthesis -root_buf BUFx8_ASAP7_75t_R -buf_list $bufs
set_propagated_clock [all_clocks]
estimate_parasitics -placement
repair_clock_nets
detailed_placement
estimate_parasitics -placement
repair_timing -setup -setup_margin 15
detailed_placement
check_placement -verbose
global_connect
write_db $::env(OUT)/04.odb
