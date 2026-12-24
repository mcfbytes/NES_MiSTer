// SPDX-License-Identifier: GPL-3.0-or-later
//============================================================================
//  nes_ram_a5.sv -- the NES core's RAMs wider than a byte on the DE25-Nano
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

// rtl/dpram.vhd's dpram where BYTES > 1: port A read/write with byte enables, port B read only, one clock. One a5_tdp
// per byte, because Quartus Prime Pro leaves a byte-enabled true dual-port RAM in logic (docs/DE25-NES.md).
module nes_wide_ram #(
	parameter ABITS = 5,
	parameter BYTES = 8
) (
	input  wire               clock,
	input  wire [ABITS-1:0]   address_a,
	input  wire [BYTES*8-1:0] data_a,
	input  wire               wren_a,
	input  wire [BYTES-1:0]   byteena_a,
	output wire [BYTES*8-1:0] q_a,
	input  wire [ABITS-1:0]   address_b,
	output wire [BYTES*8-1:0] q_b
);

genvar k;
generate
	for (k = 0; k < BYTES; k = k + 1) begin : lane
		a5_tdp #(.ABITS(ABITS), .BYTES(1), .BSIZE(8)) ram (
			.clock(clock),
			.address_a(address_a), .data_a(data_a[k*8 +: 8]), .wren_a(wren_a & byteena_a[k]), .byteena_a(1'b1),
			.q_a(q_a[k*8 +: 8]),
			.address_b(address_b), .data_b(8'h00), .wren_b(1'b0), .byteena_b(1'b1), .q_b(q_b[k*8 +: 8])
		);
	end
endgenerate

endmodule

`default_nettype wire
