module round_robin #(
    parameter int N = 4
) (
    input  logic         clk,
    input  logic         rst,
    input  logic [N-1:0] req,
    input  logic         accept,
    output logic [N-1:0] grant
);

  // listing:body
  logic [N-1:0] above, later, first;

  // Lines above the last winner come first. If none of them asks, all may.
  assign later = req & above;
  assign first = later != 0 ? later : req;
  assign grant = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    if (rst) above <= '0;
    // The planted fault: the winner itself stays among the lines that come first.
    else if (accept && req != 0) above <= ~(grant - 1'b1);
  end
  // end:body

endmodule
