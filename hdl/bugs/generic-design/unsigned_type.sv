// FAULT: the type given to peak_hold has no sign.
// Passes on readings from several channels, and holds the largest level that has left.
module level_meter (
    input  logic              clk,
    input  logic              rst,
    input  logic              in_valid,
    output logic              in_ready,
    input  logic        [3:0] in_channel,
    input  logic signed [7:0] in_level,
    output logic              out_valid,
    input  logic              out_ready,
    output logic        [3:0] out_channel,
    output logic signed [7:0] out_level,
    output logic              seen,
    output logic signed [7:0] peak
);

  // listing:types
  typedef logic signed [7:0] level_t;

  typedef struct packed {
    logic [3:0] channel;
    level_t     level;
  } reading_t;
  // end:types

  reading_t in_data;
  reading_t out_data;

  assign in_data.channel = in_channel;
  assign in_data.level   = in_level;
  assign out_channel     = out_data.channel;
  assign out_level       = out_data.level;

  // listing:instances
  register_slice #(
      .payload_t(reading_t)
  ) slice (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data)
  );

  peak_hold #(
      .value_t(logic [7:0])
  ) holder (
      .clk  (clk),
      .rst  (rst),
      .valid(out_valid && out_ready),
      .value(out_data.level),
      .seen (seen),
      .peak (peak)
  );
  // end:instances

endmodule
