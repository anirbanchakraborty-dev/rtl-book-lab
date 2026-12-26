// A virtual interface is a variable: it names one interface now and another one later.
module variable_tb;
  logic clk;

  link_if left (.clk);
  link_if right (.clk);

  // listing:variable
  virtual link_if pins;

  initial begin
    clk = 1'b0;
    left.data = 8'h11;
    right.data = 8'h22;
    if (pins == null) $display("pins names no interface yet");

    pins = left;
    $display("pins.data is %h", pins.data);
    pins = right;
    $display("pins.data is %h", pins.data);

    pins.data = 8'h33;
    #1;
    $display("left has %h, right has %h", left.data, right.data);
    // end:variable

    assert (left.data == 8'h11 && right.data == 8'h33)
    else $error("the wrong link was written");
    $display("pass: one variable, two links");
    $finish;
  end
endmodule
