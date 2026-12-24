// 8-bit unsigned adder that stops at 255.
module satadd (
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [7:0] y
);
  logic [8:0] sum;
  assign sum = {1'b0, a} + {1'b0, b};
  assign y = sum[8] ? 8'hff : sum[7:0];
endmodule
