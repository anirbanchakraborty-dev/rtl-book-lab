// Planted fault: the enable reaches only the lower four bits.
module register8 (
    input  logic       clk,
    input  logic       en,
    input  logic [7:0] d,
    output logic [7:0] q
);

  always_ff @(posedge clk) begin
    if (en) q[3:0] <= d[3:0];
    q[7:4] <= d[7:4];
  end

endmodule
