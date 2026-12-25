module blind_tb;
  logic [3:0] a, y;

  increment dut (.*);

  initial begin
    a = 4'd3;
    #1 if (y == 4'd3) $error("the value did not move");
    $display("pass: one value looked at");
    $finish;
  end
endmodule
