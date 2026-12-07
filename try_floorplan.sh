#!/bin/bash
# Usage: ./try_floorplan.sh edge   or   ./try_floorplan.sh diagonal
case "$1" in edge|diagonal) ;; *) echo "Say edge or diagonal"; exit 1;; esac
export FP=$1 OUT=out_$1; mkdir -p $OUT; source stage.sh
stage TT none 01_floorplan
stage TT none 02_power_pins
stage SS 02   03_place
stage SS 03   04_cts
stage FF 04   04b_hold
stage SS 04b  04d_grt_repair
echo "Done: $FP"
