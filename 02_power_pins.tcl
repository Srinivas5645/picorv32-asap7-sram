read_db $::env(OUT)/01.odb

add_global_connection -net VDD -pin_pattern {^VDD$} -power
add_global_connection -net VSS -pin_pattern {^VSS$} -ground
global_connect

# The halo keeps standard cells 2 um away from each SRAM
tapcell -distance 25 -tapcell_master TAPCELL_ASAP7_75t_R \
  -endcap_master TAPCELL_ASAP7_75t_R -halo_width_x 2 -halo_width_y 2

set_voltage_domain -name CORE -power VDD -ground VSS
define_pdn_grid -name grid -voltage_domains CORE -pins {M6}
add_pdn_stripe -grid grid -layer M1 -width 0.018 -followpins
add_pdn_stripe -grid grid -layer M2 -width 0.018 -followpins
add_pdn_stripe -grid grid -layer M5 -width 0.12  -spacing 0.072 -pitch 5.4 -offset 0.300
add_pdn_stripe -grid grid -layer M6 -width 0.288 -spacing 0.096 -pitch 5.4 -offset 0.513
add_pdn_connect -grid grid -layers {M1 M2}
add_pdn_connect -grid grid -layers {M2 M5}
add_pdn_connect -grid grid -layers {M5 M6}

# SRAM power pins are on M4, so connect them up to the M5 straps
define_pdn_grid -name sram_grid -voltage_domains CORE -macro \
  -orient {R0 R180 MX MY} -halo {1.9 1.9 1.9 1.9} -default
add_pdn_connect -grid sram_grid -layers {M4 M5}
pdngen

# External bus on the top edge, the rest wherever is best
set ext {}
foreach p [[ord::get_db_block] getBTerms] {
  if {[string match ext_* [$p getName]]} { lappend ext [$p getName] }
}
set_io_pin_constraint -region top:* -pin_names $ext
place_pins -hor_layers M4 -ver_layers M5

# Report any power problem, but keep going so you can look at the layout
foreach net {VDD VSS} {
  if {[catch {check_power_grid -net $net} msg]} { puts "POWER CHECK $net: $msg" }
}
write_db $::env(OUT)/02.odb
