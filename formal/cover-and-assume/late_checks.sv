// The rules of late_ones, what is assumed about its neighbours, and the cases that have to be possible.
module late_checks (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic       in_ready;
  logic       out_valid;
  logic [3:0] out_data;

  late_ones dut (.*);

  // listing:memory
  logic       started = 1'b0;
  logic       unanswered;
  logic       waiting;
  logic [7:0] shown;
  logic [7:0] word;
  logic [3:0] offered;
  logic [3:0] since;
  logic [1:0] results;

  always_ff @(posedge clk) begin
    started    <= 1'b1;
    unanswered <= in_valid && !in_ready;
    shown      <= in_data;
    waiting    <= out_valid && !out_ready;
    offered    <= out_data;
    if (out_valid && out_ready && results != 2'd3) results <= results + 1'b1;
    if (in_valid && in_ready) begin
      since <= 4'd1;
      word  <= in_data;
    end else if (since == 4'd8) begin
      if (out_ready) since <= 4'd0;
    end else if (since != 4'd0) begin
      since <= since + 1'b1;
    end
    if (rst) begin
      unanswered <= 1'b0;
      waiting    <= 1'b0;
      since      <= 4'd0;
      results    <= 2'd0;
    end
  end
  // end:memory

  always_comb if (!started) assume (rst);

  // listing:sender
`ifndef ANY_SENDER
  always_comb begin
    if (started && unanswered) begin
      holds_valid : assume (in_valid);
      holds_data : assume (in_data == shown);
    end
  end
`endif
  // end:sender

  // listing:extra
`ifdef ALWAYS_READY
  always_comb assume (out_ready);
`endif

`ifdef WAITS_FOR_READY
  always_comb if (started && !in_ready) assume (!in_valid);
`endif

`ifdef NEVER_PAUSES
  always_comb if (started) assume (in_valid);
`endif
  // end:extra

  // listing:rules
  always_comb begin
    if (started && !rst) begin
      takes_eight : assert (out_valid == (since == 4'd8));
      if (out_valid) counts_ones : assert (out_data == 4'($countones(word)));
      if (waiting) offer_stands : assert (out_valid && out_data == offered);
    end
  end
  // end:rules

  // listing:cases
  always_comb begin
    if (started && !rst) begin
      sender_waits : cover (unanswered);
      result_taken : cover (out_valid && out_ready);
      receiver_waits : cover (waiting);
      all_ones : cover (out_valid && out_data == 4'd8);
      three_results : cover (results == 2'd3);
    end
  end
  // end:cases

endmodule
