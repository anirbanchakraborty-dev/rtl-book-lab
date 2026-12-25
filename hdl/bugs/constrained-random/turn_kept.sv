module round_robin #(
    parameter int N = 4
) (
    input  logic         clk,
    input  logic         rst,
    input  logic [N-1:0] req,
    input  logic         accept,
    output logic [N-1:0] grant
);

  logic [N-1:0] later, first;
  logic [N-1:0] above = '0;

  // Lines above the last winner come first. If none of them asks, all may.
  assign later = req & above;
  assign first = later != 0 ? later : req;
  assign grant = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    // The planted fault: only power-up clears the turn, and a reset leaves it.
    if (accept && req != 0) above <= ~(grant | (grant - 1'b1));
  end

endmodule
