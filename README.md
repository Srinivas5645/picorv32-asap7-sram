# PicoRV32 with two SRAM macros on ASAP7 (academic 7nm)

Physical implementation of the [PicoRV32](https://github.com/YosysHQ/picorv32) RISC-V core with 2 KB of on-chip memory, built from two 256 x 32 SRAM macros. Two macro floorplans were compared, and one was routed. Timing is met at 1 GHz in the slow, typical and fast corners with extracted parasitics.

ASAP7 is a predictive kit for research and teaching, and cannot be manufactured. The SRAMs are abstract models (FakeRAM) with a size, pins and timing, but no real layout inside.

![Routed layout](images/SRAM_Final_Layout.png)

## Results (edge floorplan)

| Metric | Result |
|---|---|
| Clock | 1 GHz (1000 ps) |
| Die size | 68 x 68 um |
| Cell and macro area | 2,290 um2, of which the SRAMs are 688 um2 |
| Utilisation | 53% |
| Router DRC violations | 0 |
| Power grid check | VDD and VSS fully connected |
| Power at 1 GHz (typical corner, default activity) | 16.5 mW |

| Corner | Setup slack | Hold slack | Slew/cap violations |
|---|---|---|---|
| Slow | +11.9 ps | +33.3 ps | 0 |
| Typical | +326 ps | +39.6 ps | 0 |
| Fast | +495 ps | +14.3 ps | 0 |

## Which macro floorplan is better?

Each SRAM is tall and thin, 8.36 x 42 um, with its signal pins along one long side. Both floorplans use the same die, and every step up to the planned routes used the same settings.

- **Edge:** both SRAMs on the right, with a 5 um channel between them
- **Diagonal:** one at the top left and one at the bottom right, with pins facing the core

| Slow corner, planned routes, before final repair | Edge | Diagonal |
|---|---|---|
| Wirelength after placement | 51,628 um | 52,937 um |
| Wirelength after global route | 82,054 um | 81,634 um |
| Routing track use | 17.6% | 17.8% |
| Overflow | 0 | 0 |
| Setup slack | -12.2 ps | -16.9 ps |
| Hold slack | -5.6 ps | -9.4 ps |

**Result: nearly a tie.** The edge version had slightly better timing, so it was taken through routing. The differences are small enough that another run could change the order. The memory controller registers everything going to and from the SRAMs, and there are plenty of spare routing tracks, so macro position matters less here than it would on a congested design.

**Diagonal floorplan, placed but not routed**

![Diagonal floorplan](images/SRAM_Diagonal.png)

**The channel in the edge version:** wires run up and down the channel to reach the second SRAM, and also cross over the first one on upper metals.

![Channel between the SRAMs](images/SRAM_Zoom.png)

## Memory controller

`src/soc.v` connects the CPU to the SRAMs.

- Addresses 0x000 to 0x7FF use the SRAMs. Everything else goes to the external bus.
- The SRAM models can only write whole 32-bit words. For byte and half-word stores, the controller reads the word, changes the right bytes and writes it back.
- The CPU boots from external memory, because the SRAMs are empty at power-up.

A random test program in `sim/` passes all 164 read-back checks in RTL simulation with Icarus Verilog.

## Timing notes

- **Hold in the slow corner:** fast-corner hold repair found nothing to fix, but the slow corner still failed by 5.6 ps on planned routes. The worst path ran from the `resetn` input to a flop. One hold buffer fixed it, so hold has to be checked in every corner.
- **Macro power:** the SRAM power pins are on M4 and connect to the M5 straps that cross each macro.
- **Halo:** standard cells are kept 2 um away from each SRAM.

## Scripts

| File | Stage |
|---|---|
| `setup.sh`, `00_synth.ys`, `speed.abc` | Copy the kit and synthesise |
| `01_floorplan.tcl` | Die and both macro floorplans |
| `02_power_pins.tcl` | Tap cells, power grid, macro power and pins |
| `03_place.tcl` | Placement and setup repair |
| `04_cts.tcl`, `04b_hold.tcl` | Clock tree, then fast-corner hold repair |
| `04d_grt_repair.tcl`, `04e_hold.tcl` | Setup and slow-corner hold repair on planned routes |
| `05_route.tcl` | Routing and fillers |
| `06_signoff.tcl` | Parasitic extraction, timing and power |

```bash
bash setup.sh
bash try_floorplan.sh edge
bash try_floorplan.sh diagonal
bash compare.sh
bash finish.sh edge
```

`setup.sh` expects the ASAP7 kit from the [first 7nm project](https://github.com/Srinivas5645/picorv32-asap7-pnr) and a copy of the ASAP7 platform from [OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts) in `~/pd/orfs`.

## Limitations

- The SRAM models have one set of timing numbers, used in all three corners.
- One set of wire parasitics is used for all three corners.
- Only the router's own DRC check was run. Separate DRC and LVS have not been done.
- Power uses default switching activity. IR drop has not been analysed.
- The design was simulated at RTL only, not after synthesis or layout.

## Related projects

- [PicoRV32 on SKY130 (130nm)](https://github.com/Srinivas5645/picorv32-sky130-pnr): full flow to GDS with clean DRC and LVS
- [PicoRV32 on ASAP7 (7nm)](https://github.com/Srinivas5645/picorv32-asap7-pnr): the same core at 1 GHz without SRAMs

## Credits

- CPU design: [PicoRV32](https://github.com/YosysHQ/picorv32) by Claire Xenia Wolf, ISC licence
- Process kit: ASAP7, from Arizona State University with Arm. SRAM models: FakeRAM 2.0.
- Tools: Yosys, OpenROAD, Icarus Verilog
- The controller, scripts and this README were written with an AI assistant (Claude)

**Author:** Srinivas Narasimhan Kaushik
