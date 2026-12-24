// Every word that goes in comes out once and unchanged, whatever the two
// clocks do.
module words (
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

  word_crossing #(.WIDTH(2)) dut (.*);

  // listing:property
  logic in_started = 1'b0, out_started = 1'b0;
  logic [1:0] sent = '0, taken = '0;
  logic [1:0] kept;

  always_ff @(posedge in_clk) begin
    in_started <= 1'b1;
    if (!in_rst && in_valid && in_ready) begin
      sent <= sent + 1'b1;
      kept <= in_data;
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
      assert (sent == taken || sent == taken + 2'd1);
      if (!in_rst && in_ready) assert (sent == taken);
      if (!out_rst && out_valid) assert (sent != taken && out_data == kept);
    end
  end
  // end:property

endmodule
