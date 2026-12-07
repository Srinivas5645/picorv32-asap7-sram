# The SRAM inputs need 50 ps of hold, so expect some hold buffers
source common.tcl
set_propagated_clock [all_clocks]
estimate_parasitics -placement
repair_timing -hold -hold_margin 5
detailed_placement
check_placement -verbose
global_connect
write_db $::env(OUT)/04b.odb
