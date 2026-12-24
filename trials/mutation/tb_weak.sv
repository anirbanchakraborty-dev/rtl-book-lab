// Weak test: it only looks at the value after reset.
`timescale 1ns / 1ps
module tb;
  logic       clk = 1'b0;
  logic       rst = 1'b1;
  logic       en = 1'b0;
  logic [1:0] count;

  counter dut (.clk(clk), .rst(rst), .en(en), .count(count));

  initial begin
    #5 clk = 1'b1;
    #5 clk = 1'b0;
    if (count === 2'd0) $display("TB_PASS");
    else $display("TB_FAIL");
    $finish;
  end
endmodule
