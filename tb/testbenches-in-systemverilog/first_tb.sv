// listing:signals
module first_tb;
  logic clk, rst;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [7:0] in_a, in_b;
  logic [15:0] out_product;

  serial_multiplier #(.WIDTH(8)) dut (.*);

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end
  // end:signals

  // listing:story
  initial begin
    rst       = 1'b1;
    in_valid  = 1'b0;
    in_a      = 8'd0;
    in_b      = 8'd0;
    out_ready = 1'b1;
    repeat (2) @(negedge clk);
    rst      = 1'b0;

    in_valid = 1'b1;
    in_a     = 8'd3;
    in_b     = 8'd5;
    @(negedge clk);
    in_valid = 1'b0;

    while (!out_valid) @(negedge clk);
    assert (in_ready === 1'b0)
    else $error("a new pair is let in beside a waiting product");
    assert (out_product === 16'd15)
    else $error("3 x 5 gave %0d", out_product);
    $display("pass: 3 x 5 is %0d", out_product);
    $finish;
  end
  // end:story
endmodule
