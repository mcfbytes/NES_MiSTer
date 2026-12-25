# The NES core on the DE25-Nano

What this port changes in the core, and why. The shell and the framework are in [DE25.md](DE25.md).

## The DE10 text is upstream's

Every DE25 edit to a Verilog file of the core is under `` `ifdef MISTER_DE25 ``; `tb/de25/nes_de10_same.sh` checks that
the rest is upstream's, line for line, but for the capability string in `NES.sv`. VHDL has no preprocessor: the four
VM2413 files that Quartus Prime Pro refuses are copies in `de25/rtl/vm2413`, and the same script checks that they are
upstream's files with only the listed edits. When upstream changes, pass the new commit as BASE and move the default.

## Clocks

The DE10 retunes one PLL between NTSC and PAL/Dendy. No IOPLL on this board can be retuned that way, so there are two,
both always running, and four glitch-free selectors (`de25/rtl/pll.sv`, `nes_clkmux`):

| | NTSC (`de25/core_mhz`) | PAL, Dendy (`de25/vid_alt_mhz`) | DE10 PAL |
|---|---|---|---|
| clk85 (SDRAM) | 85.909091 | 79.807692 | 79.805136 |
| CLK_VIDEO | 42.954545 | 53.205128 | 53.203424 |
| clk (master) | 21.477273 | 26.602564 | 26.601712 |

PAL is 32 ppm fast, the closest one integer IOPLL gets from 50 MHz. `rtl/pll_region.sv` is upstream's and unmodified:
its reconfiguration writes go nowhere and its `pal_applied`, the last step of its sequence, moves the selectors. From
0.6 us before to 5 us after, it holds the SDRAM controller at NOP, the core in reset and downloads stalled.
BENCH: eight region switches with behavioural PLLs and selectors lose no SDRAM data and issue no command within 0.9 us
before or 5 us after the clocks move.
`make-ip.sh` writes the PAL PLL only beside a `de25/vid_mhz`, so that file repeats `core_mhz`; the `de25_pll_vid` and
`de25_clkmux` it also makes are not in the qsf.

The selector is the core's own IP, `de25/ip_core/nes_clkmux.ip`: the framework's `de25_clkmux` without its enable port.
A selector with the enable needs a clock gate, and beside the shell only one finds a site. COMPILE (the Minimig port's
G1 probes, 2026-12-20): two or three selectors with the enable failed placement (Errors 175001, 175006, 24403) at every
PLL site tried; three without it fit, use no clock gate and meet timing. Four, as here, and the PAL PLL at
`IOPLL_X63_Y0_N84` have not been fitted (UNMEASURED).

## SDRAM

The chip needs tRCD of 2 clocks here, one more than upstream's controller gives, and requests are sampled two clk85
after the clk edge that launches them. `rtl/sdram.sv` finds that edge with a toggle (`sdram_phase`), so a request is taken
at a fixed point. Save and savestate traffic (channel 2) starts only when neither the PPU nor the CPU can ask within the
next access (`mem_quiet`, or while the core is paused). At the PAL clocks accesses are 7 clk85 apart (87.7 ns); at NTSC
they stay 8 apart (93.1 ns).

BENCH (2026-12-24, Verilator, the real `NES` module and controller, a program that reads VRAM and runs DMC and
OAM DMA while rendering, channel 2 busy): clk85 edges from the data's arrival to the clk edge that uses it, worst over
all alignments and release points tried, with every read and write checked against the chip. The multicycle constraint
needs 2. The controller of the first DE25 release returns wrong data in the same bench: it must not be brought back.

| | NTSC, Vs. | PAL | Dendy |
|---|---|---|---|
| PPU read | 3 | 2 | 2 |
| CPU read, at `cart_ce` | 3 | 5 | 5 |
| CPU read, at `cpu_ce` | 11 | 11 | 11 |

## RAMs

Quartus Prime Pro leaves a byte-enabled true dual-port RAM in logic (Info 276007). `nes_wide_ram`
(`de25/rtl/nes_ram_a5.sv`) is one RAM per byte, for the PPU's OAM and the composite decoder's line store.

## Saves

`save_idle` (DE25.md, "Telling the host that a save has changed") is the inverse of `save_we` in `NES.sv`: a CPU write to
cart RAM in SDRAM, or anywhere in a cart with flash saves; a write to the EEPROM RAM; a savestate's SDRAM writes; a
load from the host. The mapper's `save_written` is not used: it misses cart RAM mapped at $8000 and up, which MMC5
allows. A game that uses cart RAM as work RAM reports a write all the time, and the host fetches as before.
READ from the source; not run on a board.
