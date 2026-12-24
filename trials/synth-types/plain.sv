// The same accumulator with the width written out.
module dut (
    input  logic        clk,
    input  logic        rst,
    input  logic [11:0] d,
    output logic [11:0] q
);
  always_ff @(posedge clk) begin
    if (rst) q <= 12'd0;
    else q <= q + d;
  end
endmodule
