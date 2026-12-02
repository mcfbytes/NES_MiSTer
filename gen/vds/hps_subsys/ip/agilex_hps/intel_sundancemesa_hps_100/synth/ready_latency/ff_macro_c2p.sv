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


module ff_macro_c2p # (
 parameter DATA_WIDTH = 256,
 parameter NUM_FLOPS = 1, // based on number of flops you need in 1 dir 
 parameter USE_HYPER_REGISTER = 1 // default on
 ) (
 input logic clk,

 input [DATA_WIDTH -1:0] in_data,

 output [DATA_WIDTH -1:0] out_data

);


generate
    if (USE_HYPER_REGISTER) begin : c2p_hipi_reg
        (* altera_attribute = {"-name FORCE_HYPER_REGISTER_FOR_CORE_PERIPHERY_TRANSFER ON; -name HYPER_REGISTER_DELAY_CHAIN 350"} *)
        reg [DATA_WIDTH-1:0] in_data_reg [NUM_FLOPS:0];

        assign in_data_reg[0] = in_data;
        genvar i;
        for (i=0 ; i<NUM_FLOPS ; i=i+1 ) begin : hps_c2p_ff
            always @(posedge clk) begin
                in_data_reg[i+1] <= in_data_reg[i];
            end
        end
        assign out_data = in_data_reg[NUM_FLOPS];
    end else begin : c2p_reg
	// no hipi attribute
        reg [DATA_WIDTH-1:0] in_data_reg [NUM_FLOPS:0];

        assign in_data_reg[0] = in_data;
        genvar i;
        for (i=0 ; i<NUM_FLOPS ; i=i+1 ) begin : hps_c2p_ff
            always @(posedge clk) begin
                in_data_reg[i+1] <= in_data_reg[i];
            end
        end
        assign out_data = in_data_reg[NUM_FLOPS];
    end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RHIKesr8kNwZd3Mx4ytbSjT3VSpvnYyf3KLSJtYCLsHJW5Qltf4IHylIX7Ws4wvUHROfPN5AFE4Oib3lytwD2Bcb+8c72UDjJYMz/eXBcNxgBvFOX/8kjIgjCTMpTB6BjmLM5jQ3vD4ua+r0j7+Rmk0XFu9/3xBZgRMOjrPtmy3MUs7vc5mCM9pmE1YM5FepNBOFsctsf62yroAy6N0NoyG4kqDmoKINGAdFJWXJ5z+PgiCx+OfwcCU0TGPjLWsohYB9/O0MR+E42kR7agLfj6qHHM3ZttWlES6rQR/9XpTh4GjOzQvdIoBz27L+rjRBQ6ouek+w7ygkx6URTyH65PssgCQsOdMWe+C6UhHmWJWhTRDkh2u8Xj1FwqoyiaFaD+mC0ZyqeNFDMZfy/jmAQwIPLkFIV1O2CblE8Ejm0Pie5AEhGg9KnipVq7p9TIrwIeT+7avrhBi9588lxCUch4nKELG1S8tPIUP+SFYd3FyUe0ek4GHSjV7pTkFcFKCG+yMnoDZc36VcT3v8JhSP7oTg5JVBnRrd/JWBDrxUfZVAU6ip/an1utoeWdcLPw7d6iLRWXiqEFpgQUUZELuEd9gWWnCN1hOaOFdnXqUHnPbcmZKqoor/ETutP9kgSwu+u3hpHAwZEFL4vqilg+UGCFkHq9dHCweRNcPZonZsnXjZj2tfen+59vMACum/In+vN5tfuRMdseGH73xJ1WwEva0YLcFROoAtjW8vu9IfTejXWZukVyGUHzt7q3SMA77AxioHCb6qwXLid1ArUPUhGxv"
`endif