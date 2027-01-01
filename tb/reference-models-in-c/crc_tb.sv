// Two CRC units at work at the same time, each one with a model of its own.
module crc_tb;
  logic clk, rst;
  logic [1:0] done;

  initial begin
    clk = 0;
    forever #5 clk = !clk;
  end

  crc_tester first (.clk, .rst, .done(done[0]));
  crc_tester second (.clk, .rst, .done(done[1]));

  initial begin
    rst = 1;
    repeat (2) @(negedge clk);
    rst = 0;
    wait (&done);
    $display("pass: 2 units, 2000 cycles each");
    $finish;
  end
endmodule
