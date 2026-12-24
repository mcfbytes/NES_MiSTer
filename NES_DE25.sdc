# SPDX-License-Identifier: GPL-3.0-or-later
# NES.sdc for this board's clock names, read after the shell's (docs/DE25-NES.md). Both regions' clocks are timed; one
# reaches the core at a time.
set nes_ntsc [get_clocks -nowarn {*|emu|pll|pll_core|de25_pll_core_outclk*}]
set nes_pal  [get_clocks -nowarn {*|emu|pll|pll_pal|de25_pll_vid_alt_outclk*}]
if {[get_collection_size $nes_ntsc] == 0 || [get_collection_size $nes_pal] == 0} {
	post_message -type critical_warning "NES_DE25.sdc: no clock *|emu|pll|pll_core|de25_pll_core_outclk* or *|emu|pll|pll_pal|de25_pll_vid_alt_outclk*: the two regions' clocks are timed against each other"
} else {
	set_clock_groups -logically_exclusive -group $nes_ntsc -group $nes_pal
}

# clk85 to clk and back takes two clk85 cycles (NES.sdc's multicycle 2 setup / 1 hold)
foreach nes_name {*|emu|pll|pll_core|de25_pll_core_outclk2 *|emu|pll|pll_pal|de25_pll_vid_alt_outclk2} {
	set nes_clk [get_clocks -nowarn $nes_name]
	if {[get_collection_size $nes_clk] == 0} {
		post_message -type critical_warning "NES_DE25.sdc: no clock $nes_name (clk): the SDRAM crossings are unbounded"
	} else {
		set nes_sdram [get_registers -nowarn {*|emu|sdram|*}]
		if {[get_collection_size $nes_sdram] > 0} {
			set_multicycle_path -from $nes_sdram -to $nes_clk -start -setup 2
			set_multicycle_path -from $nes_sdram -to $nes_clk -start -hold 1
			set_multicycle_path -from $nes_clk -to $nes_sdram -setup 2
			set_multicycle_path -from $nes_clk -to $nes_sdram -hold 1
		}
	}
}
# but the toggle that marks clk's edges must arrive in one: a register-to-register exception outranks the clocks' above
set nes_phase [get_registers -nowarn {*|emu|sdram_phase}]
set nes_ph_q  [get_registers -nowarn {*|emu|sdram|ph_q[0]}]
if {[get_collection_size $nes_phase] == 0 || [get_collection_size $nes_ph_q] == 0} {
	post_message -type critical_warning "NES_DE25.sdc: no register *|emu|sdram_phase or *|emu|sdram|ph_q\[0\]: the clk edge marker is timed at two clk85 cycles, not one"
} else {
	set_multicycle_path -from $nes_phase -to $nes_ph_q -setup 1
	set_multicycle_path -from $nes_phase -to $nes_ph_q -hold 0
}

# static after a game is loaded, as on the DE10
set_false_path -from [get_registers -nowarn {*|emu|mapper_flags*}]
set_false_path -from [get_registers -nowarn {*|emu|downloading*}]

# the PLLs' locked outputs, asynchronous, into the first of two flops
set_false_path -to [get_registers -nowarn {*|emu|sdram_init_sr[0]}]
set_false_path -to [get_registers -nowarn {*|emu|pll_region|lock_c[0]}]
# the region selectors take their select into each input clock's domain themselves (de25_clkmux, glitch-free)
set_false_path -from [get_registers -nowarn {*|emu|pll_region|pal_c[1]}] -to [get_registers -nowarn {*|emu|pll|sel_*}]
