source common.tcl
set o $::env(OUT)
set c $::env(C)
set_propagated_clock [all_clocks]
define_process_corner -ext_model_index 0 X
extract_parasitics -ext_model_file kit/rcx_patterns.rules
write_spef $o/06.spef
read_spef $o/06.spef
puts "=== CORNER $c ==="
report_worst_slack -max
report_worst_slack -min
report_tns
report_checks -path_delay max > $o/06_setup_$c.rpt
report_checks -path_delay min > $o/06_hold_$c.rpt
report_check_types -max_slew -max_capacitance -violators > $o/06_drv_$c.rpt
if {$c == "TT"} { report_power }
