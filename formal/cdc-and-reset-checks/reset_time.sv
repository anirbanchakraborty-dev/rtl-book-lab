// Both resets last until each clock has ticked, and then until each has ticked once more.
module reset_time (
    input  logic in_clk,
    input  logic out_clk,
    output logic ready_to_start
);

  // listing:body
  logic in_first = 1'b0, out_first = 1'b0;
  logic in_second = 1'b0, out_second = 1'b0;

  always_ff @(posedge in_clk) begin
    in_first <= 1'b1;
    if (in_first && out_first) in_second <= 1'b1;
  end

  always_ff @(posedge out_clk) begin
    out_first <= 1'b1;
    if (in_first && out_first) out_second <= 1'b1;
  end

  assign ready_to_start = in_second && out_second;
  // end:body

endmodule
