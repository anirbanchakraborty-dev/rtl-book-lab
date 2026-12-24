module pulse_crossing #(
    parameter int STAGES = 2
) (
    input  logic in_clk,
    input  logic in_rst,
    input  logic in_pulse,
    input  logic out_clk,
    input  logic out_rst,
    output logic out_pulse
);

  // listing:body
  logic level, seen, previous;

  // The domain of in_clk
  always_ff @(posedge in_clk) begin
    if (in_rst) level <= 1'b0;
    else if (in_pulse) level <= !level;
  end

  // The domain of out_clk
  synchronizer #(
      .STAGES(STAGES)
  ) level_to_out (
      .clk(out_clk),
      .rst(out_rst),
      .d  (level),
      .q  (seen)
  );

  always_ff @(posedge out_clk) begin
    if (out_rst) previous <= 1'b0;
    else previous <= seen;
  end

  assign out_pulse = seen != previous;
  // end:body

endmodule
