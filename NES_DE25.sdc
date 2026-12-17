# SPDX-License-Identifier: GPL-3.0-or-later
# The NES core's own constraints on the DE25-Nano (NES.sdc's, with this board's clock names): read after the shell's.
# The core's PLL is de25_pll_core: outclk0 clk85, outclk1 CLK_VIDEO, outclk2 clk (clk85/4), outclk3 clk85 at +208
# degrees (SDRAM_CLK only). The SDRAM controller runs on clk85 and the console reads its outputs on clk, so the
# crossing takes two clk85 cycles (NES.sdc's multicycle 2 setup / 1 hold).
set nes_clk [get_clocks -nowarn {*|emu|pll|pll_core|de25_pll_core_outclk2}]
if {[get_collection_size $nes_clk] == 0} {
	post_message -type critical_warning "NES_DE25.sdc: no clock *|emu|pll|pll_core|de25_pll_core_outclk2 (clk): the SDRAM crossings are unbounded"
} else {
	set nes_sdram [get_registers -nowarn {*|emu|sdram|*}]
	if {[get_collection_size $nes_sdram] > 0} {
		set_multicycle_path -from $nes_sdram -to $nes_clk -start -setup 2
		set_multicycle_path -from $nes_sdram -to $nes_clk -start -hold 1
		set_multicycle_path -from $nes_clk -to $nes_sdram -setup 2
		set_multicycle_path -from $nes_clk -to $nes_sdram -hold 1
	}
}

# static after a game is loaded, as on the DE10
set_false_path -from [get_registers -nowarn {*|emu|mapper_flags*}]
set_false_path -from [get_registers -nowarn {*|emu|downloading*}]

# the PLL's locked output, two flops into clk85 (NES.sv: sdram_init_sr): the first flop samples an asynchronous signal
set_false_path -to [get_registers -nowarn {*|emu|sdram_init_sr[0]}]
