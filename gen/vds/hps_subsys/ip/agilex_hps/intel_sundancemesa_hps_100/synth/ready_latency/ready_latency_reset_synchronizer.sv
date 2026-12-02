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


//
// Module : ready_latency_reset_synchronizer
// Description :
//     2-stage reset synchronizer used for ready latency reset. Takes an
//     asynchronous, active high reset input (rst_async) and synchronizes it
//     to the rising edge of the clock (clk). The output (rst_sync) is active
//     high and safe for use in the clk domain. 
//     This module is intended to be used for Agilex 5 HPS ready latency
//     adapters for the fabric-facing bridges. HPS IP generation should
//     automatically instantiate and connect the HPS reset output (h2f_reset)
//     to the synchronizer input and synchronizer output to each bridge ready
//     latency adapter. This ensures HPS reset and the bridge soft-logic
//     resets are synchronized to the bridge clocks.
//
module ready_latency_reset_synchronizer (
    input logic clk,
    input logic rst_async,    // asynchronous active high input reset
    output logic rst_sync     // synchronized active high output reset 
);

    // 2-stage synchronizer register
    logic [1:0] sync_reg;

    // asynchronous assertion, synchronous deassertion of reset
    always_ff @(posedge clk or posedge rst_async) begin
        if (rst_async) begin
            sync_reg <= 2'b11;    // assert reset synchronously
        end else begin
            sync_reg <= {sync_reg[0], 1'b0}; // Shift in '0' to release reset
        end
    end

    // Output is the last stage of the synchronizer
    assign rst_sync = sync_reg[1];

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RHoYDHkaZoo74XkWsSm+1gPrVunIsPQgv4SBHfHSDMGelaI8jMFIKJVuo8RU9sjwC++hxV+Lzs0llkwglPfPaCXWyabROyNrCITDJJ+6Nmr5/vK5OR/B6qYYg+ICbZWsg0lnQ/bSCBE2FEQWCGG1LSA/Nik3Dg537CqmswSMM3U5Fr3MH2Q3v9uzay//RZcRMbiYK76yRq2h6x0P14JZjzlaXLVHPeFRUYBDPvDG6p4Ae3UjhWatYd0rVtDaFzSEyzbmvQy7wQ+w/CX8k0JqTMFgY+DBzupDNOSbOI2NHPCiFY87YC94W+fgL6HeyRZAqM6E+EssZKYoqSX/1GKLSISTDX77ppVKzUuQM5hQ36xDYoyePemDHan5nhKlQiKlIjc4GoPNTA01l7ZBfuSzGNylW22WS2mIXftI0oDKliOus9Z0Iv7M5G1CXiFWteNRj3xy52UErmWGrL6OLMJ95DgQHzIn+wok2AF0Yjwy3ht0X87L4vME+p7GDKMDt/gmDRYYN74Eex++4m4zQqn9WDWznG6rpD9WjONkbeuWUR805/Sc7ojvmYb8XKkVcNj149PiA2s5mp7kyCEorxKvqcE5uWI9lQ18gYwDJKt+GFwEQyodYUN64NLcMU9d7wS/tWJXSdfXn87U5GlP10X8C70wcnKO301zIpDLQxZINPOQCZwn9Phq3CE+/PPMR9wEa9/CdDO6mhJaCZhhL+fF1ShgTxTsLAvhQ3P6xLBMKNyLYIpJmT9cxVoJoZzNPLZYjErJjhOnbQWH3bNN64Kw8lu"
`endif