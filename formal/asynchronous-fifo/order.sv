// Every word comes out once, unchanged and in order, for any two clocks.
// A small FIFO of four words keeps the proof short.
module order (
    input logic       in_clk,
    input logic       in_rst,
    input logic       in_valid,
    input logic [1:0] in_data,
    input logic       out_clk,
    input logic       out_rst,
    input logic       out_ready
);

  logic in_ready, out_valid;
  logic [1:0] out_data;

  async_fifo #(
      .ADDR_BITS(2),
      .WIDTH    (2)
  ) dut (
      .*
  );

  // listing:property
  logic in_started = 1'b0, out_started = 1'b0;
  logic [2:0] sent = '0, taken = '0;
  logic [2:0] waiting;
  logic [1:0] kept[4];

  assign waiting = sent - taken;

  always_ff @(posedge in_clk) begin
    in_started <= 1'b1;
    if (!in_rst && in_valid && in_ready) begin
      kept[sent[1:0]] <= in_data;
      sent <= sent + 1'b1;
    end
  end

  always_ff @(posedge out_clk) begin
    out_started <= 1'b1;
    if (!out_rst && out_valid && out_ready) taken <= taken + 1'b1;
  end

  always @($global_clock) begin
    if (!in_started || !out_started) begin
      assume (in_rst && out_rst);
    end else begin
      assume (!$rose(in_rst) && !$rose(out_rst));
      assert (waiting <= 4);
      if (!in_rst && in_ready) assert (waiting < 4);
      if (!out_rst && out_valid) assert (waiting > 0 && out_data == kept[taken[1:0]]);
    end
  end
  // end:property

endmodule
