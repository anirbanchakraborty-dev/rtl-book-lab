// Bug: the second register stores at the other half of the edges.
module one_clock (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] d,
    output logic [7:0] q
);
  // listing:body
  logic       phase;
  logic [7:0] first;

  always_ff @(posedge clk) begin
    if (reset) phase <= 1'b0;
    else phase <= !phase;
    first <= d;
    if (phase) q <= first;
  end
  // end:body
endmodule
