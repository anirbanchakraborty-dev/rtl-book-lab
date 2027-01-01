// The FIFO between two stream links, and the start of the test that the command line names.
module fifo_uvm_tb;
  import uvm_pkg::*;
  import fifo_tests::*;

  logic clk, rst;
  logic [3:0] count;

  stream_if before_it (.*);
  stream_if after_it (.*);

  fifo dut (
      .clk,
      .rst,
      .in_valid (before_it.valid),
      .in_ready (before_it.ready),
      .in_data  (before_it.data),
      .out_valid(after_it.valid),
      .out_ready(after_it.ready),
      .out_data (after_it.data),
      .count
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  initial begin
    rst             = 1'b1;
    before_it.valid = 1'b0;
    after_it.ready  = 1'b0;
    repeat (2) @(negedge clk);
    rst = 1'b0;
  end

  // listing:start
  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("fifo_uvm_tb.vcd");
      $dumpvars(0, fifo_uvm_tb);
    end
    uvm_config_db#(virtual stream_if)::set(null, "*.env.before_it.*", "wires", before_it);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.after_it.*", "wires", after_it);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.*", "before_it", before_it);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.*", "after_it", after_it);
    run_test();
  end
  // end:start
endmodule
