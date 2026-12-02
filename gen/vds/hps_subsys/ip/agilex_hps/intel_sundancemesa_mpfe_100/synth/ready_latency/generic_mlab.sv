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


// Copyright 2021 Intel Corporation. 
//
// This reference design file is subject licensed to you by the terms and 
// conditions of the applicable License Terms and Conditions for Hardware 
// Reference Designs and/or Design Examples (either as signed by you or 
// found at https://www.altera.com/common/legal/leg-license_agreement.html ).  
//
// As stated in the license, you agree to only use this reference design 
// solely in conjunction with Intel FPGAs or Intel CPLDs.  
//
// THE REFERENCE DESIGN IS PROVIDED "AS IS" WITHOUT ANY EXPRESS OR IMPLIED
// WARRANTY OF ANY KIND INCLUDING WARRANTIES OF MERCHANTABILITY, 
// NONINFRINGEMENT, OR FITNESS FOR A PARTICULAR PURPOSE. Intel does not 
// warrant or assume responsibility for the accuracy or completeness of any
// information, links or other items within the Reference Design and any 
// accompanying materials.
//
// In the event that you do not agree with such terms and conditions, do not
// use the reference design file.
/////////////////////////////////////////////////////////////////////////////

(* altera_attribute = "-name SYNCHRONIZER_IDENTIFICATION OFF" *)
module generic_mlab #(
    parameter WIDTH = 8,
    parameter ADDR_WIDTH = 5
)(
    input clk,
    input [WIDTH-1:0] din,
    input [ADDR_WIDTH-1:0] waddr,
    input we,
    input re,
    input [ADDR_WIDTH-1:0] raddr,
    output [WIDTH-1:0] dout
);

localparam DEPTH = 1 << ADDR_WIDTH;
(* ramstyle = "mlab" *) reg [WIDTH-1:0] mem[0:DEPTH-1];

reg [WIDTH-1:0] dout_r;
always @(posedge clk) begin
    if (we)
        mem[waddr] <= din;
    if (re)
        dout_r <= mem[raddr];
end

assign dout = dout_r;

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RFTL4jZgOk861MB0HpyhF7wsiNi7Oznb3d8e9utnzy4gxxDSa/eFOEfY9uAZL41LY08J0KFtdRSXeHfSRQVeuAsd4mgq2L12v9eP5oCS8syPzn08SDLHNfWjuphwFJKoOWexAXRSo7O9JOeLZDEGb+ziBciCbsR/mV2A7LHtfayjhQcnRNf79KfF15ANkeiFp+uaVO4m/o8kVFkQPmTsu+HyA/weye+Xv8pEwHQQCeSJSrep4RPgrjhbtiRdoxw6TrYoYqBkCnwYpLyXTTWJvM4OBpBMupOVup9R8N6xIj0XWaWXIv77Zy4weeKCN6hD3oeu553r2WYqp6oK3aoKzYW503xlwhIRvZ59o8D9JfwUXk0+A+BTWmvvU0Xg/cT5RWt+ePeskKda7G25QTxzGs4pKvCB7/mVLyLIbGiUM5EEtPB+XcH3hElPlJUBTJXnTPpz3BbPJFTtFmlu9NAaYEhejcf5Om6Ly6aTLaewH43eb0If9gzlZbrP4OM2gcTJUrtshNF1J5mM8N4B5IjdJvSHy2hk4ddePoOWgTqwYtolN3ZrGlbTMnhw7o5TQ4ZkvHUadC7CT5jSSemFp8Fcr/bW+UQm8rL8/6NTebZDBrTgMdVRKY6DBgOY71ayqjZszMQyYS97VmuClMHgteYj64YUSoCaLTBpkaPE/LfrP2FYTkKLeFelGEA+TA3VKFsw8aO3VWzB3h+HQzECr/qhrD5769mqsJ/ef34qBxwLCrxyQAYsuys0rAuD9y3u914ZnfxyViHHb8O+dFlu+BjCxvO"
`endif