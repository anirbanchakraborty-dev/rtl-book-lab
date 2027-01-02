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
  logic [$clog2(N)-1:0] turn;

  // The planted fault: the turn counts the words and ignores who sent them.
  // listing:counted
  assign later = req & ({N{1'b1}} << turn);
  assign first = later != 0 ? later : req;
  assign grant = first & (~first + 1'b1);

  always_ff @(posedge clk) begin
    if (rst) turn <= '0;
    else if (accept && req != 0) turn <= turn == $clog2(N)'(N - 1) ? '0 : turn + 1'b1;
  end
  // end:counted

endmodule
