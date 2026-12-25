// Bug: the second register has a divided clock of its own.
module one_clock (
    input  logic       clk,
    input  logic       reset,
    input  logic [7:0] d,
    output logic [7:0] q
);
  // listing:body
  logic       slow;
  logic [7:0] first;

  always_ff @(posedge clk) begin
    if (reset) slow <= 1'b0;
    else slow <= !slow;
    first <= d;
  end

  always_ff @(posedge slow) q <= first;
  // end:body
endmodule
