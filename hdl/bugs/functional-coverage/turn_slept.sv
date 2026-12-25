module round_robin #(
    parameter int N = 4
) (
    input  logic         clk,
    input  logic         rst,
    input  logic [N-1:0] req,
    input  logic         accept,
    output logic [N-1:0] grant
);

  logic [N-1:0] above, later, first;
  logic [2:0] quiet;

  // Lines above the last winner come first. If none of them asks, all may.
  assign later = req & above;
  assign first = later != 0 ? later : req;
  assign grant = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    if (rst) begin
      above <= '0;
      quiet <= '0;
    end else if (req == 0) begin
      // The planted fault: the eighth clock without a request puts the arbiter to sleep, and it forgets the turn.
      if (quiet == 7) above <= '0;
      else quiet <= quiet + 1'b1;
    end else begin
      quiet <= '0;
      if (accept) above <= ~(grant | (grant - 1'b1));
    end
  end

endmodule
