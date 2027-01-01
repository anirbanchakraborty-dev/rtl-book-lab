// Two locks with different codes get the same guesses. As long as no guess is right, nobody can tell them apart.
module two_locks (
    input logic        clk,
    input logic        rst,
    input logic        start,
    input logic [15:0] guess
);

  // listing:property
  (* anyconst *) logic [15:0] code_a, code_b;
  logic busy_a, busy_b, done_a, done_b, opened_a, opened_b;
  logic [15:0] tried_a, tried_b;  // inside the locks; the script gives them ports
  logic [1:0] digit_a, digit_b;
  logic wrong_a, wrong_b;

  lock a (.code(code_a), .busy(busy_a), .done(done_a), .opened(opened_a),
          .tried(tried_a), .digit(digit_a), .wrong(wrong_a), .*);
  lock b (.code(code_b), .busy(busy_b), .done(done_b), .opened(opened_b),
          .tried(tried_b), .digit(digit_b), .wrong(wrong_b), .*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  always_comb begin
    assume (started || rst);
    assume (guess != code_a && guess != code_b);
    if (started) begin
      same_busy : assert (busy_a == busy_b);
      same_done : assert (done_a == done_b);
      same_opened : assert (opened_a == opened_b);
    end
  end
  // end:property

  // listing:helpers
  always_comb begin
    if (started) begin
      same_place : assert (tried_a == tried_b && digit_a == digit_b);
      a_is_wrong : assert (!busy_a || wrong_a || ((tried_a ^ code_a) >> (4 * digit_a)) != 0);
      b_is_wrong : assert (!busy_b || wrong_b || ((tried_b ^ code_b) >> (4 * digit_b)) != 0);
    end
  end
  // end:helpers

endmodule
