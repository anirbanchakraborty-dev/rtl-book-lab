`timescale 1ns / 1ps

module squares (
    input  logic        clk,
    input  logic [ 7:0] number,
    output logic [15:0] square
);

  logic [15:0] rows  [256];
  logic [ 7:0] asked;

  initial $readmemh("squares.hex", rows);

  always_ff @(posedge clk) begin
    asked  <= number;
    square <= rows[asked];
  end

endmodule
