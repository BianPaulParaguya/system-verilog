`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/02/2025 12:36:03 PM
// Design Name: 
// Module Name: wconv_4in_3out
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


module wconv_4in_3out #(
  parameter int DWIDTH_IN  = 384,
  parameter int DWIDTH_OUT = 512
)(
  input  logic                  clk,
  input  logic                  rst_n,     
  input  logic                  valid_in,
  input  logic [DWIDTH_IN-1:0]  data_in,
  output logic                  valid_out,
  output logic [DWIDTH_OUT-1:0] data_out
);

 typedef enum logic [1:0] {
    RECV_CHUNK_0 = 2'h0,
    RECV_CHUNK_1 = 2'h1,
    RECV_CHUNK_2 = 2'h2,
    RECV_CHUNK_3 = 2'h3
  } state_t;

  state_t curr_state, next_state;

  logic [383:0] hold384; 
  logic [255:0] hold256; 
  logic [127:0] hold128; 

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      curr_state <= RECV_CHUNK_0;
      hold384    <= '0;
      hold256    <= '0;
      hold128    <= '0;
      data_out   <= '0;
      valid_out  <= 1'b0;
    end else begin
      curr_state <= next_state;
      valid_out  <= 1'b0; 

      unique case (curr_state)
        RECV_CHUNK_0: begin
          if (valid_in) begin
            hold384 <= data_in;
          end
        end

        RECV_CHUNK_1: begin
          if (valid_in) begin
            data_out  <= { hold384, data_in[383:256] };
            valid_out <= 1'b1;
            hold256   <= data_in[255:0];
          end else begin
            data_out  <= { hold384, 128'b0 };
            valid_out <= 1'b1;
          end
        end

        RECV_CHUNK_2: begin
          if (valid_in) begin
            data_out  <= { hold256, data_in[383:128] };
            valid_out <= 1'b1;
            hold128   <= data_in[127:0];
          end else begin
            data_out  <= { hold256, 256'b0 };
            valid_out <= 1'b1;
          end
        end

        RECV_CHUNK_3: begin
          if (valid_in) begin
            data_out  <= { hold128, data_in };
            valid_out <= 1'b1;
          end else begin
            data_out  <= { hold128, 384'b0 };
            valid_out <= 1'b1;
          end
        end

        default: ;
      endcase
    end
  end

  always_comb begin
    next_state = curr_state;
    unique case (curr_state)
      RECV_CHUNK_0: next_state = (valid_in) ? RECV_CHUNK_1 : RECV_CHUNK_0;
      RECV_CHUNK_1: next_state = (valid_in) ? RECV_CHUNK_2 : RECV_CHUNK_0;
      RECV_CHUNK_2: next_state = (valid_in) ? RECV_CHUNK_3 : RECV_CHUNK_0;
      RECV_CHUNK_3: next_state = RECV_CHUNK_0; 
      default:      next_state = RECV_CHUNK_0;
    endcase
  end
endmodule
