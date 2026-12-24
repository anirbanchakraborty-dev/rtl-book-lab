// Strong test: every input combination, checked against a model each cycle.
`timescale 1ns / 1ps
module tb;
  logic       clk = 1'b0;
  logic       rst = 1'b1;
  logic       en = 1'b0;
  logic [1:0] count;
  logic [1:0] model = 2'd0;
  int         errors = 0;

  counter dut (.clk(clk), .rst(rst), .en(en), .count(count));

  task automatic step(input logic r, input logic e);
    rst = r;
    en  = e;
    #5 clk = 1'b1;
    if (r) model = 2'd0;
    else if (e) model = model + 2'd1;
    #5 clk = 1'b0;
    if (count !== model) errors++;
  endtask

  initial begin
    step(1, 0);
    for (int i = 0; i < 6; i++) step(0, 1);
    for (int i = 0; i < 3; i++) step(0, 0);
    for (int i = 0; i < 4; i++) begin
      step(0, 1);
      step(0, 0);
    end
    step(1, 1);
    step(0, 1);
    step(1, 0);
    step(0, 0);
    if (errors == 0) $display("TB_PASS");
    else $display("TB_FAIL");
    $finish;
  end
endmodule
