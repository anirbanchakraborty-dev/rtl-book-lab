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
  logic [N-1:0] above, last, allowed, later, first;
  logic [3:0] streak;

  // The planted fault: after 16 words in a row an input is left out. If it asks alone, there is
  // no grant, and the arbiter sends a word of 0 that no input has sent.
  assign allowed = streak == 15 ? req & ~last : req;

  // Lines above the last winner come first. If none of them asks, all may.
  assign later   = allowed & above;
  assign first   = later != 0 ? later : allowed;
  assign grant   = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    if (rst) begin
      above  <= '0;
      last   <= '0;
      streak <= '0;
    end else if (accept && req != 0) begin
      above  <= ~(grant | (grant - 1'b1));
      last   <= grant;
      streak <= grant == last ? streak + 1'b1 : '0;
    end
  end
  // end:fault

endmodule
