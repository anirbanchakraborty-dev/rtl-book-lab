// Every input pair, design against the C model.
module tb;
  import "DPI-C" function int sat_add(input int a, input int b);

  logic [7:0] a, b, y;
  satadd dut (.a(a), .b(b), .y(y));

  initial begin
    for (int i = 0; i < 256; i++) begin
      for (int j = 0; j < 256; j++) begin
        a = 8'(i);
        b = 8'(j);
        #1;
        if (int'(y) != sat_add(i, j))
          $fatal(1, "MISMATCH a=%0d b=%0d design=%0d model=%0d", i, j, y, sat_add(i, j));
      end
    end
    $display("PASS 65536 pairs");
    $finish;
  end
endmodule
