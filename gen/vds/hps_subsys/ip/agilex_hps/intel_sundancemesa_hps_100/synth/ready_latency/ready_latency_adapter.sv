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


`timescale 1ns / 100ps

// this module has zero ready latency input and non zero latency output


module ready_latency_adapter # (
 parameter READY_LATENCY_OUT = 2,
 parameter PAYLOAD_WIDTH = 256,
 parameter LOG_DEPTH = 3,
 parameter BUFFER_TYPE = "MLAB"
) (  
 output logic         in_ready,
 input  logic            in_valid,
 input  logic   [PAYLOAD_WIDTH-1: 0]  in_data,
 // Interface: out
 input  logic             out_ready,
 output logic          out_valid,
 output logic [PAYLOAD_WIDTH-1: 0] out_data,
  // Interface: clk
 input logic          clk,
 // Interface: reset
 input logic           reset

 /*AUTOARG*/);

   // ---------------------------------------------------------------------
   //| Signal Declarations
   // ---------------------------------------------------------------------
   
   logic [PAYLOAD_WIDTH-1:0]   in_payload;
   logic [PAYLOAD_WIDTH-1:0]   out_payload;
   logic            in_ready_wire;
   logic            out_valid_wire;
   logic [2:0]      fifo_fill;
   logic    rdreq;
   logic empty;   

   logic [READY_LATENCY_OUT-1:0] in_ready_dly_reg;
   logic in_ready_dly;
   assign in_ready_dly = (READY_LATENCY_OUT > 0) ? in_ready_dly_reg[0] : in_ready;

   logic fifo_wr_req;
   assign fifo_wr_req = (in_valid === 1'b1) && (in_ready_dly === 1'b1);
 
   localparam DEPTH = 2 ** LOG_DEPTH -1 ;

   // ---------------------------------------------------------------------
   //| Payload Mapping
   // ---------------------------------------------------------------------
   always @* begin
     in_payload = {in_data};
     {out_data} = out_payload;
   end

   // ---------------------------------------------------------------------
   //| FIFO
   // ---------------------------------------------------------------------                           
    scfifo_s # (
      .LOG_DEPTH (LOG_DEPTH),
      .WIDTH (PAYLOAD_WIDTH),
      .ALMOST_FULL_VALUE (DEPTH-1),
      .SHOW_AHEAD (1),
      .BUFFER_TYPE (BUFFER_TYPE)
    ) fifo_inst ( 
       .clock        (clk),
       .aclr       (1'b0),
       .sclr (reset),
       //.in_ready   (),
       .wrreq  (fifo_wr_req),      
       .data    (in_payload),
      //.out_ready  (out_ready),
       .rdreq      (rdreq),
       .q (out_payload),
       .usedw (fifo_fill),
       .empty (empty),
       .full (full),
       .almost_empty (),
       .almost_full ()
       );

   // ---------------------------------------------------------------------
   //| Ready & valid signals.
   // ---------------------------------------------------------------------
   always @* begin
      in_ready = ( DEPTH- fifo_fill > READY_LATENCY_OUT);
   end

    always @(posedge clk) begin
        in_ready_dly_reg[READY_LATENCY_OUT-1] <= in_ready;
        for (int i = 0; i < READY_LATENCY_OUT - 1; i++) begin
            in_ready_dly_reg[i] <= in_ready_dly_reg[i+1];
        end
    end

    generate
      if (BUFFER_TYPE == "MLAB") begin 
        assign out_valid = !empty;
      end
      else begin
        always @(posedge clk) begin
          out_valid <= !empty;
        end
      end
    endgenerate

   // ---------------------------------------------------------------------
   //| Read logic
   // ---------------------------------------------------------------------
   // read when out ready and fifo not empty

assign rdreq = out_ready && !empty;



endmodule


`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "4ra3A06s2hiKLpqx2I0/9P+YWAlSS1JCjiqP9koOOpLlGsl4l1X2wrdaLpY/74jVjUh+bSriELsyTIZewIofnbQ0NTYtBKEpf6hwOd9iFp9C/WE1SXYM8X9j6JbB14aowjNI5/Vc3niQAk5P1oHg4YgvbBsYq3HZsf4lsuWcDMr3TaXvq8p3wW+nR6/sDPETlBu4rtnQqlAt4U3jyy/WTHvC0kzkfxzTxdY8DP6m6RGBoFaeK17cBmNyxFUTBSQRbMb5mx7LK3c5pltKhqNdg/WO6m87cyx1Vm58dWe1fkvCDSxhfxSZ8fDW5IeOuzaw3Zi5SazBliLiJL4ueHblkzENkyz1WhR1+ZMyFRtegRhnMgLE/ycn2vbJIWRD0YSRYEXYCYB+xE7ftLpJJIDwi63tmdQYHodQnt28Y5uZghBhfNtFT3T8GiZuxlpUOr4BoBw4bFPH1XK8pd7g5zAz291mYlBWpXdvl6I5Rze8l1pUWEoetLQj/sujHbu2/LWzAn7VkVxETiDE2WFi7a+YfNj2BM0XVCRC+WVrObK/hJBStOdY0JDSd9tjuVXEh1a/ot/Z0mzYWkcQrCfof6WXNl4KcOUsYb2sFMvQgND8d4yFY9K1+a7NkTPBEJkGhQtkdkr6Bbw3Lho/z/Zee359em62JM2HxbLhgRQ9rIRptCEjV02g8SDWscW5fTudLsiRa5asZkjgyejiC2RiDlWgNXaFrJSci+2druq3n3yQsy6m4BgMb1VmfE0lBBBD4M4yOUC3xhVF1/yphxx3GlbZ48lvRws1rwsggYNWgYTajOMEb747G5Ma/phsZmUSj/S1vOsE2yCmiIiFv8NQj9XQM1tgZ+2PLddR3m8LnstKGLFIRyV3VvrrLGd6igJoGJbxTw2ACpIGzHXoCphB6pjaqhEb3dsrGTr85unbQLo/AfmvimArtmfWs/scmW8TaT8sNee8E6/QdVtJu1N62J2KwEwbLnAb+SDh1QuaOokXabXPqgMjVy2lAh64mSbmsu7q"
`endif