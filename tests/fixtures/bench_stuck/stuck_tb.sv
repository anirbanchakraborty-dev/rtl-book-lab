module stuck_tb;
  logic [3:0] a, y;

  increment dut (.*);

  initial begin
    a = 4'd3;
    #1
    if (y == 4'd4) $display("pass: one value checked");
    else $display("the program gives up without an error");
    $finish;
  end
endmodule
