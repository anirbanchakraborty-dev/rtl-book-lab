// A SystemVerilog testbench for the translated design.
`timescale 1ns / 1ps
module tb;
  logic       clk = 1'b0;
  logic       rst = 1'b1;
  logic [3:0] q;

  count4 dut (
      .clk(clk),
      .rst(rst),
      .q(q)
  );

  task automatic tick;
    #5 clk = 1'b1;
    #5 clk = 1'b0;
  endtask

  initial begin
    tick;
    rst = 1'b0;
    for (int i = 1; i <= 20; i++) begin
      tick;
      if (q !== 4'(i)) $fatal(1, "count mismatch at step %0d", i);
    end
    $display("mixed design counted 20 steps correctly");
    $finish;
  end
endmodule
