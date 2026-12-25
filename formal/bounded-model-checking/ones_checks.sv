// The rules about serial_ones without sequences, in the form that Yosys reads.
module ones_checks (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic       in_ready;
  logic       out_valid;
  logic [3:0] out_data;

  logic       started = 1'b0;
  logic       fresh;
  logic       waiting;
  logic [3:0] offered;
  logic [3:0] since;
  logic [7:0] word;

  serial_ones dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data)
  );

  // listing:memory
  always_ff @(posedge clk) begin
    started <= 1'b1;
    fresh   <= rst;
    waiting <= out_valid && !out_ready;
    offered <= out_data;
    if (in_valid && in_ready) begin
      since <= 4'd1;
      word  <= in_data;
    end else if (since == 4'd9) begin
      since <= '0;
    end else if (since != '0) begin
      since <= since + 1'b1;
    end
    if (rst) begin
      waiting <= 1'b0;
      since   <= '0;
    end
  end
  // end:memory

`ifndef NO_RESET_FIRST
  // listing:start
  always_comb if (!started) assume (rst);
  // end:start
`endif

  // listing:rules
  always_comb begin
    if (started && !rst) begin
      if (fresh) begin
        ready_after_reset : assert (in_ready);
      end
      if (waiting) begin
        offer_stands : assert (out_valid);
        result_stands : assert (out_data == offered);
      end
      if (since != '0) begin
        takes_eight : assert (out_valid == (since == 4'd9));
        closed_while_busy : assert (!in_ready);
      end
      if (since == 4'd9) begin
        counts_ones : assert (out_data == 4'($countones(word)));
      end
    end
  end
  // end:rules

endmodule
