`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/02/2025 12:48:50 PM
// Design Name: 
// Module Name: wconv_4in_3out_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module wconv_4in_3out_tb;

  localparam int DWIDTH_IN  = 384;
  localparam int DWIDTH_OUT = 512;

  logic                  clk;
  logic                  rst_n;
  logic                  valid_in;
  logic [DWIDTH_IN-1:0]  data_in;
  logic                  valid_out;
  logic [DWIDTH_OUT-1:0] data_out;

  wconv_4in_3out #(
    .DWIDTH_IN (DWIDTH_IN),
    .DWIDTH_OUT(DWIDTH_OUT)
  ) dut (
    .clk      (clk),
    .rst_n    (rst_n),
    .valid_in (valid_in),
    .data_in  (data_in),
    .valid_out(valid_out),
    .data_out (data_out)
  );

  initial clk = 1'b0;
  always  #5 clk = ~clk;

  initial begin
    rst_n    = 1'b0;
    valid_in = 1'b0;
    data_in  = '0;
    #50;
    rst_n = 1'b1;
  end

  int i;
  initial begin
    @(posedge rst_n);
    @(posedge clk);

    for (i = 0; i < 32; i++) begin
      @(posedge clk);
      valid_in <= 1'b1;
      data_in <= {
        128'hA0000000000000000000000000000000 + i[31:0],
        128'hB0000000000000000000000000000000 + i[31:0],
        128'hC0000000000000000000000000000000 + i[31:0]
      };
    end

    @(posedge clk);
    valid_in <= 1'b0;
    data_in  <= '0;

    repeat (6) @(posedge clk);
    $finish;
  end
endmodule
