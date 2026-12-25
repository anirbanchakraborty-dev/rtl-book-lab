// Planted bug: the level is read from the plain bits, which have no sign.
module reading_queue (
    input  logic              clk,
    input  logic              rst,
    input  logic              in_valid,
    output logic              in_ready,
    input  logic        [1:0] in_channel,
    input  logic signed [7:0] in_level,
    output logic              out_valid,
    input  logic              out_ready,
    output logic        [1:0] out_channel,
    output logic signed [7:0] out_level,
    output logic              out_alarm,
    output logic        [3:0] waiting
);

  // listing:types
  typedef struct packed {
    logic [1:0] channel;
    logic signed [7:0] level;
  } reading_t;

  localparam logic signed [7:0] LIMIT = 8'sd100;
  // end:types

  // listing:body
  reading_t offered;
  logic [9:0] oldest;

  assign offered.channel = in_channel;
  assign offered.level   = in_level;

  fifo store (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (offered),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (oldest),
      .count    (waiting)
  );

  assign out_channel = oldest[9:8];
  assign out_level   = oldest[7:0];
  assign out_alarm   = out_valid && oldest[7:0] > LIMIT;
  // end:body

endmodule
