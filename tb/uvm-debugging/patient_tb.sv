// The FIFO and the skid buffer, with one agent on each of the three links.
module patient_tb;
  import uvm_pkg::*;
  import patient_tests::*;

  logic clk, rst;
  logic [3:0] count;

  // listing:links
  stream_if first (.*);
  stream_if middle (.*);
  stream_if last (.*);

  fifo buffer (
      .clk,
      .rst,
      .in_valid (first.valid),
      .in_ready (first.ready),
      .in_data  (first.data),
      .out_valid(middle.valid),
      .out_ready(middle.ready),
      .out_data (middle.data),
      .count
  );

  skid_buffer skid (
      .clk,
      .rst,
      .in_valid (middle.valid),
      .in_ready (middle.ready),
      .in_data  (middle.data),
      .out_valid(last.valid),
      .out_ready(last.ready),
      .out_data (last.data)
  );
  // end:links

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  initial begin
    rst         = 1'b1;
    first.valid = 1'b0;
    last.ready  = 1'b0;
    repeat (2) @(negedge clk);
    rst = 1'b0;
  end

  // listing:start
  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("patient_tb.vcd");
      $dumpvars(0, patient_tb);
    end
    uvm_config_db#(virtual stream_if)::set(null, "*.env.first.*", "wires", first);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.middle.*", "wires", middle);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.last.*", "wires", last);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.stall", "first", first);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.stall", "middle", middle);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.stall", "last", last);
    run_test();
  end
  // end:start
endmodule
