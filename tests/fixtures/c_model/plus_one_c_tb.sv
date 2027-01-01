module plus_one_c_tb;
  import "DPI-C" function int plus_one_model(input int x);

  logic [3:0] a, y;
  plus_one dut (.*);

  initial begin
    for (int i = 0; i < 15; i++) begin
      a = 4'(i);
      #1;
      if (int'(y) != plus_one_model(i)) $fatal(1, "%0d gives %0d", i, y);
    end
    $display("pass");
    $finish;
  end
endmodule
