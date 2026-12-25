// The second register stores at every second edge of the one clock.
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
    if (!phase) q <= first;
  end
  // end:body
endmodule
