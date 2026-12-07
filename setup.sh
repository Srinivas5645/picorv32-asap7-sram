#!/bin/bash
# Reuse the 7nm kit from the first project and add the SRAM model
set -e
P=~/pd/orfs/flow/platforms/asap7
[ -e kit ] || cp -r ~/pd/picorv32_7nm/kit kit
cp $P/lib/NLDM/fakeram7_256x32.lib kit/sram.lib
cp $P/lef/fakeram7_256x32.lef kit/sram.lef
yosys -q 00_synth.ys
grep -E "cells|fakeram|Chip area" 00_synth.rpt
