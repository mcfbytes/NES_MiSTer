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

module add_a_b_s0_s1 #(
    parameter SIZE = 5
)(
    input [SIZE-1:0] a,
    input [SIZE-1:0] b,
    input s0,
    input s1,
    output [SIZE-1:0] out
);
    wire [SIZE:0] left;
    wire [SIZE:0] right;
    wire temp;
    
    assign left = {a ^ b, s0};
    assign right = {a[SIZE-2:0] & b[SIZE-2:0], s1, s0};
    assign {out, temp} = left + right;
    
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RGP5Yw1d+isrFleYhwzoxal3Mn7C2/b7fVYy+fba9eyvQXmD2Y67RI8JmVrEXgxV82xKmci2yzSGGmwG4qf01nlqsupsDrKulIGwXL9gFADxfDUKxu9AeT4/jmFiswKCzOOV/edXH7eq+9v0CQeAVHTo0C+A+dGJRS11SDVSv3K81FhKJn/kjZULxrkF9rPa0K36QsCcv9AiUvYEtRpcv245YlohFGJc0uGjS2b9AC1caBWXrIxdqxMvcvHLGDH2IRo+IfPomx1aSOCRBoVVc8EVoha9Ym+TIRT3e+qBmF6FyCcs15MJ6fEnVLEgvjE1yDjuyLmlTjYpLz3vFOIEkGnNY28W+yCdPyxCUtFTG4GXeDKwyuKR3gUFhHLnURs9TLK0y+1+/u58/Um5vIOwuIEE2MWEraBmQBoNF9y7uB6fkd9pNXmMdjrk4GkkL74pgTvIAmio0Rt96HcUCzIEIrJS4b6zWPKOpEH3x4brmZdo7XDB2ApHFESHEQGkeAK6OaaVRPowlc65xVghqmtjwtNyixaNhdYtbjUUVpfSxURQnjcVq5yZ1GEs5c42qSjA968RO1drOkvMiDmrHG9p5Znso9KefmFdt/6HECBW2grENP5RvSkoYYM1ijuSueX767Knj2JlwMbfBJ2U0k4pP6w806QI1VIx+3SQuuSK4ApFwIDuLIhO3sF/qxkdvvBjAxd/WZhO/Fw5IXY23S/KT7vP+aahn3oUbeqpbGQE36kdnO6kB5DOK/kE0w5qiyDZAsNg8atCWvndU7aGnXaARDV"
`endif