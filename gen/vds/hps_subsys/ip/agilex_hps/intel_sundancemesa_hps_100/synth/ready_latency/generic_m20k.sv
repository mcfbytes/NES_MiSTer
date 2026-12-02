// (C) 2001-2026 Altera Corporation. All rights reserved.
// Your use of Altera Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License Subscription 
// Agreement, Altera IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the applicable 
// agreement for further details.


// // Copyright 2021 Intel Corporation. 
// //
// // This reference design file is subject licensed to you by the terms and 
// // conditions of the applicable License Terms and Conditions for Hardware 
// // Reference Designs and/or Design Examples (either as signed by you or 
// // found at https://www.altera.com/common/legal/leg-license_agreement.html ).  
// //
// // As stated in the license, you agree to only use this reference design 
// // solely in conjunction with Intel FPGAs or Intel CPLDs.  
// //
// // THE REFERENCE DESIGN IS PROVIDED "AS IS" WITHOUT ANY EXPRESS OR IMPLIED
// // WARRANTY OF ANY KIND INCLUDING WARRANTIES OF MERCHANTABILITY, 
// // NONINFRINGEMENT, OR FITNESS FOR A PARTICULAR PURPOSE. Intel does not 
// // warrant or assume responsibility for the accuracy or completeness of any
// // information, links or other items within the Reference Design and any 
// // accompanying materials.
// //
// // In the event that you do not agree with such terms and conditions, do not
// // use the reference design file.
// /////////////////////////////////////////////////////////////////////////////

(* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION OFF" *)
module  generic_m20k   #(
    parameter WIDTH = 8,
    parameter ADDR_WIDTH = 5
)(
    input clk,
    input [WIDTH-1:0] din,
    input [ADDR_WIDTH-1:0] waddr,
    input we,
    input re,
    input [ADDR_WIDTH-1:0] raddr,
    output [WIDTH-1:0] dout,
    input sclr
    );

    localparam DEPTH = 1 << ADDR_WIDTH;
    altera_syncram  altera_syncram_component (
                .address_a (waddr),
                .address_b (raddr),
                .clock0 (clk),
                .data_a (din),
                .wren_a (we),
                .rden_b (re),
                .q_b (dout),
                .aclr0 (1'b0),
                .aclr1 (1'b0),
                .address2_a (1'b1),
                .address2_b (1'b1),
                .addressstall_a (1'b0),
                .addressstall_b (1'b0),
                .byteena_a (1'b1),
                .byteena_b (1'b1),
                .clock1 (1'b1),
                .clocken0 (1'b1),
                .clocken1 (1'b1),
                .clocken2 (1'b1),
                .clocken3 (1'b1),
                .data_b ({WIDTH{1'b1}}),
                .eccencbypass (1'b0),
                .eccencparity (8'b0),
                .eccstatus (),
                .q_a (),
                .rden_a (1'b1),
                .sclr (sclr),
                .wren_b (1'b0));
    defparam
        altera_syncram_component.address_aclr_b  = "NONE",
        altera_syncram_component.address_reg_b  = "CLOCK0",
        altera_syncram_component.clock_enable_input_a  = "BYPASS",
        altera_syncram_component.clock_enable_input_b  = "BYPASS",
        altera_syncram_component.clock_enable_output_b  = "BYPASS",
        altera_syncram_component.enable_ecc  = "FALSE",
        altera_syncram_component.enable_force_to_zero  = "FALSE",
        altera_syncram_component.optimization_option  = "HIGH_SPEED",
        altera_syncram_component.intended_device_family  = "Agilex 5",
        altera_syncram_component.lpm_type  = "altera_syncram",
        altera_syncram_component.numwords_a  = DEPTH,
        altera_syncram_component.numwords_b  = DEPTH,
        altera_syncram_component.operation_mode  = "DUAL_PORT",
        altera_syncram_component.outdata_aclr_b  = "NONE",
        altera_syncram_component.outdata_sclr_b  = "SCLEAR",
        altera_syncram_component.outdata_reg_b  = "CLOCK0",
        altera_syncram_component.power_up_uninitialized  = "FALSE",
        altera_syncram_component.ram_block_type  = "M20K",
        altera_syncram_component.read_during_write_mode_mixed_ports  = "DONT_CARE",
        altera_syncram_component.widthad_a  = ADDR_WIDTH,
        altera_syncram_component.widthad_b  = ADDR_WIDTH,
        altera_syncram_component.width_a  = WIDTH,
        altera_syncram_component.width_b  = WIDTH,
        altera_syncram_component.width_byteena_a  = 1;


endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RH2g1eWz3CLjEoVQGNSh0RBuOTfHGNW20wYTRqX+j2+CQfJrCx8OY0Wcx5fyE1p8hSBb6Oh494jK/ATJ6GoE8JfFe9JVtzKrCC43HlVjkgoiU2WIp0L8jFT8rnnf5UcbJ62My4BQr72x5RWAYG02Ixavz3WUsTl5yddhbq5MR6Ndv32UhVWuxqwbvfUaieBdRop54IMsxJfNBmtR4XRacslN91tJYNb18HxWKJynPooOc2gfO3V9k07V1p0o3R8Sln50SwlZHQ1Esb6CjvpDPKvj+Ti/iQE3pSTD0PuQzGOWmZ3yy1YlCIU6tihmu72GEFBl1/DbgoUqD8mqRe75LBQoQ6x43h1cu7fFzTfxnVuisMLqcOifsrAFCvAwS2gzc3exnw5DjU3TvxcrQD09qE2cryAtNi1yUvijO4HrSBx4sExmTK9aqdfQdwivu8DyJvqb23Gn7i4+VMLMYbmti6/tng+jLZTg/x/WmTxEubXyN+Wr7Q9/7nTdim9rDLT1lf2q2ssHTVmMIksmRgFsDaXVMMwhmrATvjQrstWtQ0lQKne/p2uIYDmxLgFZXw1fb46gRcw7qYwzS0moHYfrjd5YE8i//6EQJpn6uwKmlnhVDRqgWqkxbBeiugtbgc2l0n+upxvRyOLWshEcG0oj+XguzbRtvIRohvCB+8UrEzKGuSzSBTjHEuckUGIMU3nYpZzxPXMeKISQPsse8myNMQoVRaTTTLpoPntqh4GjALFWZwI6V6UXgnGaj7lNNkZGEeY0Q9JBgDv3cxoDj4EIgYq"
`endif