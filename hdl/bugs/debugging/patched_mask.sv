module round_robin #(
    parameter int N = 4
) (
    input  logic         clk,
    input  logic         rst,
    input  logic [N-1:0] req,
    input  logic         accept,
    output logic [N-1:0] grant
);

  // listing:fault
  logic [N-1:0] above, later, first;

  // Lines above the last winner come first. If none of them asks, all may.
  assign later = req & above;
  assign first = later != 0 ? later : req;
  assign grant = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    if (rst) above <= '0;
    // The planted fault: a second shift clears one more line, and larger arbiters need more.
    else if (accept && req != 0) above <= ~(grant | (grant >> 1) | (grant >> 2));
  end
  // end:fault

endmodule
