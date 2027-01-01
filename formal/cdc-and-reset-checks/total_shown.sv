// The total never falls and is never ahead of the visitors, for any two clocks.
module total_shown (
    input logic in_clk,
    input logic in_rst,
    input logic enter,
    input logic out_clk,
    input logic out_rst
);

  logic [2:0] total;

  count_crossing #(
      .WIDTH(3)
  ) dut (
      .*
  );

  logic ready_to_start;
  reset_time both (.*);

  // listing:property
  logic [2:0] entered = '0, before = '0;

  always_ff @(posedge in_clk) if (!in_rst && enter) entered <= entered + 1'b1;

  always_ff @($global_clock) begin
    if (!ready_to_start) assume (in_rst && out_rst);
    else begin
      assume (!$rose(in_rst) && !$rose(out_rst));
      if (entered == 7) assume (!enter);
      if (!out_rst) before <= total;
      if (!out_rst) never_ahead : assert (total <= entered);
      if (!out_rst) never_back : assert (total >= before);
    end
  end
  // end:property
endmodule
