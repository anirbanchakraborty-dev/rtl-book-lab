// The calculator, its two links and the start of the test.
module covered_tb;
  import uvm_pkg::*;
  import covered_tests::*;

  logic clk, rst;

  calc_if wires (
      .clk,
      .rst
  );

  calculator dut (
      .clk,
      .rst,
      .in_valid (wires.in_valid),
      .in_ready (wires.in_ready),
      .in_label (wires.in_label),
      .in_times (wires.in_times),
      .in_a     (wires.in_a),
      .in_b     (wires.in_b),
      .out_valid(wires.out_valid),
      .out_ready(wires.out_ready),
      .out_label(wires.out_label),
      .out_value(wires.out_value)
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  initial begin
    rst             = 1'b1;
    wires.in_valid  = 1'b0;
    wires.out_ready = 1'b0;
    repeat (2) @(negedge clk);
    rst = 1'b0;
  end

  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("covered_tb.vcd");
      $dumpvars(0, covered_tb);
    end
    uvm_config_db#(virtual calc_if)::set(null, "*.env.*", "wires", wires);
    run_test();
  end
endmodule
