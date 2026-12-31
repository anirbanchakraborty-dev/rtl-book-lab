// The stream arbiter with a link at each of its four inputs and one at its output.
module arbiter_tb;
  import uvm_pkg::*;
  import arbiter_tests::*;

  logic clk, rst;

  // listing:links
  stream_if from[4] (.*);
  tagged_if to (.*);

  logic [3:0] valid, ready;
  logic [31:0] data;

  for (genvar i = 0; i < 4; i++) begin : link
    assign valid[i]       = from[i].valid;
    assign data[8*i+:8]   = from[i].data;
    assign from[i].ready  = ready[i];

    initial from[i].valid = 1'b0;
  end

  turns_if turns (.*);

  stream_arbiter dut (
      .clk,
      .rst,
      .in_valid  (valid),
      .in_ready  (ready),
      .in_data   (data),
      .out_valid (to.valid),
      .out_ready (to.ready),
      .out_data  (to.data),
      .out_source(to.source)
  );
  // end:links

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  initial begin
    rst      = 1'b1;
    to.ready = 1'b0;
    repeat (2) @(negedge clk);
    rst = 1'b0;
  end

  // listing:start
  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("arbiter_tb.vcd");
      $dumpvars(0, arbiter_tb);
    end
    uvm_config_db#(virtual stream_if)::set(null, "*.env.from0.*", "wires", from[0]);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.from1.*", "wires", from[1]);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.from2.*", "wires", from[2]);
    uvm_config_db#(virtual stream_if)::set(null, "*.env.from3.*", "wires", from[3]);
    uvm_config_db#(virtual tagged_if)::set(null, "*.env.receiver", "wires", to);
    uvm_config_db#(virtual turns_if)::set(null, "*.env.turns", "wires", turns);
    run_test();
  end
  // end:start
endmodule
