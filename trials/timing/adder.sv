// Registered adder: registers on the inputs and on the sum.
module adder #(parameter int W = 8) (
    input  logic         clk,
    input  logic [W-1:0] a,
    input  logic [W-1:0] b,
    output logic [W-1:0] sum
);
  logic [W-1:0] ra, rb;
  always_ff @(posedge clk) begin
    ra  <= a;
    rb  <= b;
    sum <= ra + rb;
  end
endmodule
