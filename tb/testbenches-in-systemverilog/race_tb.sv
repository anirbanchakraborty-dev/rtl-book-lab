// listing:registers
module race_tb;
  logic clk, clk_passed_on;
  logic d_now, d_after;
  logic q_direct, q_passed_on, q_after;

  assign clk_passed_on = clk;

  one_register direct (
      .clk(clk),
      .d  (d_now),
      .q  (q_direct)
  );
  one_register passed_on (
      .clk(clk_passed_on),
      .d  (d_now),
      .q  (q_passed_on)
  );
  one_register after (
      .clk(clk_passed_on),
      .d  (d_after),
      .q  (q_after)
  );
  // end:registers

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  // listing:drive
  initial begin
    d_now   = 1'b0;
    d_after = 1'b0;
    repeat (3) @(posedge clk);
    d_now = 1'b1;  // a race with the registers
    d_after <= 1'b1;  // no race: the registers have read by then
    #1 $display("third edge:  direct %b, passed on %b, after %b", q_direct, q_passed_on, q_after);
    @(posedge clk);
    #1 $display("fourth edge: direct %b, passed on %b, after %b", q_direct, q_passed_on, q_after);
    assert (q_direct && q_passed_on && q_after)
    else $error("a register missed its value");
    $display("pass: every register holds 1 after the fourth edge");
    $finish;
  end
  // end:drive
endmodule
