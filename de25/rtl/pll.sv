// SPDX-License-Identifier: GPL-3.0-or-later
//============================================================================
//  pll.sv -- the NES core's clocks on the DE25-Nano (de25/README.md)
//
//  This program is free software; you can redistribute it and/or modify it
//  under the terms of the GNU General Public License as published by the Free
//  Software Foundation; either version 3 of the License, or (at your option)
//  any later version.
//
//  This program is distributed in the hope that it will be useful, but WITHOUT
//  ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or
//  FITNESS FOR A PARTICULAR PURPOSE.  See the GNU General Public License for
//  more details.
//
//  You should have received a copy of the GNU General Public License along
//  with this program.  If not, see <https://www.gnu.org/licenses/>.
//============================================================================

`default_nettype none

// The core's `pll` under MISTER_DE25: one IOPLL per region and four glitch-free selectors, `pal` = 1 for PAL and
// Dendy. outclk_0 clk85, _1 CLK_VIDEO, _2 clk, _3 clk85 6747 ps later. docs/DE25-NES.md has the contract.

module pll
(
	input  wire refclk,
	input  wire rst,
	input  wire pal,       // a register, any clock domain: the selectors take it into each input's own
	output wire outclk_0,
	output wire outclk_1,
	output wire outclk_2,
	output wire outclk_3,
	output wire locked     // the selected PLL's
);

reg [3:0] por = 4'hF;
always @(posedge refclk) if (por != 4'd0) por <= por - 4'd1;
wire pll_rst = rst | (por != 4'd0);

wire [3:0] ntsc, palc;
wire       locked_ntsc, locked_pal;

de25_pll_core pll_core(.refclk(refclk), .rst(pll_rst), .outclk_0(ntsc[0]), .outclk_1(ntsc[1]),
	.outclk_2(ntsc[2]), .outclk_3(ntsc[3]), .locked(locked_ntsc));
de25_pll_vid_alt pll_pal(.refclk(refclk), .rst(pll_rst), .outclk_0(palc[0]), .outclk_1(palc[1]),
	.outclk_2(palc[2]), .outclk_3(palc[3]), .locked(locked_pal));
assign locked = pal ? locked_pal : locked_ntsc;

de25_clkmux sel_ram  (.inclk0x(ntsc[0]), .inclk1x(palc[0]), .clkselect(pal), .ena(1'b1), .outclk(outclk_0));
de25_clkmux sel_vid  (.inclk0x(ntsc[1]), .inclk1x(palc[1]), .clkselect(pal), .ena(1'b1), .outclk(outclk_1));
de25_clkmux sel_clk  (.inclk0x(ntsc[2]), .inclk1x(palc[2]), .clkselect(pal), .ena(1'b1), .outclk(outclk_2));
de25_clkmux sel_ramph(.inclk0x(ntsc[3]), .inclk1x(palc[3]), .clkselect(pal), .ena(1'b1), .outclk(outclk_3));

endmodule

`default_nettype wire
