read_lef kit/tech.lef
read_lef kit/cells.lef
read_lef kit/sram.lef
foreach lib [glob kit/lib/*_TT.lib] { read_liberty $lib }
read_liberty kit/sram.lib
read_verilog soc_7nm.v
link_design soc

# Both floorplans use the same die, so the comparison is fair
initialize_floorplan -die_area {0 0 68 68} -core_area {1 1 67 67} \
  -site asap7sc7p5t
source kit/make_tracks.tcl

# Each SRAM is 8.36 x 42 um, with its signal pins on the left side.
# R0 = pins face left. MY = mirrored, so pins face right.
if {$::env(FP) == "edge"} {
  # Both on the right edge, with a 5 um channel between them
  place_macro -macro_name sram0 -location {45.1 13.0} -orientation R0
  place_macro -macro_name sram1 -location {58.5 13.0} -orientation R0
} else {
  # Diagonal: top left and bottom right, pins facing the core
  place_macro -macro_name sram0 -location {1.1 24.5} -orientation MY
  place_macro -macro_name sram1 -location {58.5 1.5} -orientation R0
}
report_design_area
write_db $::env(OUT)/01.odb
