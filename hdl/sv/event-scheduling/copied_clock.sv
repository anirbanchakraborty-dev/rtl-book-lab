// Two registers in a row. The second one uses a copy of the clock.
module copied_clock (
    input  logic       clk,
    input  logic [7:0] d,
    output logic [7:0] q
);
  // listing:body
  logic       copy;
  logic [7:0] first;

  assign copy = clk;

  always_ff @(posedge clk) first <= d;

  always_ff @(posedge copy) q <= first;
  // end:body
endmodule
