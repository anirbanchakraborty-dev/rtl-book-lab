module increment_tb;
  logic [3:0] a, y;

  increment dut (.*);

  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("increment_tb.vcd");
      $dumpvars;
    end
    for (int i = 0; i < 16; i++) begin
      a = 4'(i);
      #1
      assert (y == 4'(i + 1))
      else $error("%0d gave %0d", a, y);
    end
    $display("pass: 16 values checked");
    $finish;
  end
endmodule
