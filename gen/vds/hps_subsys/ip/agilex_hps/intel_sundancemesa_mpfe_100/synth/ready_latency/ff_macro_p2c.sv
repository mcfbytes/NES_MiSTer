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


module ff_macro_p2c # (
 parameter DATA_WIDTH = 256,
 parameter NUM_FLOPS = 1 // based on number of flops you need in 1 dir 
 ) (
 input logic clk,

 input [DATA_WIDTH -1:0] in_data ,

 output [DATA_WIDTH -1:0] out_data

);


 (* altera_attribute = {"-name FORCE_HYPER_REGISTER_FOR_PERIPHERY_CORE_TRANSFER ON"} *)
    reg [DATA_WIDTH-1:0] in_data_reg [NUM_FLOPS:0];    

    assign in_data_reg[0] = in_data;


    genvar i;
    
    generate 
    for (i=0 ; i<NUM_FLOPS ; i=i+1 ) begin : hps_p2c_ff
      always @(posedge clk) begin
          in_data_reg[i+1] <= in_data_reg[i];
      end
    end
    endgenerate

    assign out_data = in_data_reg[NUM_FLOPS];



    
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RFJp3raNrvPXEgLhBrAoFWLqAFyWXX4bu/H+NIClxItdMff+hAyJ25zT/NmB1KoqpOaCYszbznfy+DpREnkjO4hS9x5xKThXFxu8YWYI5pGNPHn3MNFK+VFFpLh8asosUCNYl+zRlONcoGQ6C5UdfzLR4IIIQgXxQ/TfBoJaIufC2AoLIUFjmscUR7OmqHQTAMHG2Tco08wMpdMco4dE+zg0b+u04bOrrlxcHBiCDt/P1sm3h5FNUzFH37t5R/KEao6p23adGEEsBIAoHuxwCT7rePOnHZQjyxxEr29bKSzbuUusBK0z8yoHoDz6yPFY1ZFHcMag8ZRBanGAGTUwH7hFn+b0Qk9R8uxfqZIlNWsfJq0avLKxi4GZh4pl/LPDKIas6iWllMqHCPE0Xb3fZBQYY8MpETArDsRg4ZmXFvalvdQqlo4ko8ScNmjtpbjPMeGiNPF7EblAqQM8NTnkCvZq4D4C30sqTqcMIkbpwCuFGg2Qeiz3ApxQik2vXCzsG3Mj3NGsdyl448ykAnSZNnedRohSm/h5CLxe7imXYcoMw+z8N/YV+k+oDjvvAm3z6sxxvLVv7xd42KRr8OdcC0eEOwYVF+0IvktCJe0I0QLCCE9AOYUU2WB1uiHG7O6OTEitHaoWtwJYA3AqIDoMj/yryybc8KDSxpgThSr1D22Jn/WTjoYhw0HwzwJa3ovI6k16nb94ceC1dRSNdHrFFN5gqfo91OS/W0vey0NU2KzWOxhq59tHYe5QmDMuDucFfjbLbkRNYEfyfEKA2oGnGFn"
`endif