module chain #(
    parameter int WIDTH  = 8,
    parameter int STAGES = 4,
    parameter bit SKID   = 1
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data
);

  // region: body
  logic [STAGES:0]            valid;
  logic [STAGES:0]            ready;
  logic [STAGES:0][WIDTH-1:0] data;

  assign valid[0]      = in_valid;
  assign in_ready      = ready[0];
  assign data[0]       = in_data;
  assign out_valid     = valid[STAGES];
  assign ready[STAGES] = out_ready;
  assign out_data      = data[STAGES];

  for (genvar i = 0; i < STAGES; i++) begin : g_stage
    if (SKID) begin : g_kind
      skid_buffer #(
          .WIDTH(WIDTH)
      ) stage (
          .clk      (clk),
          .rst      (rst),
          .in_valid (valid[i]),
          .in_ready (ready[i]),
          .in_data  (data[i]),
          .out_valid(valid[i+1]),
          .out_ready(ready[i+1]),
          .out_data (data[i+1])
      );
    end else begin : g_kind
      stream_register #(
          .WIDTH(WIDTH)
      ) stage (
          .clk      (clk),
          .rst      (rst),
          .in_valid (valid[i]),
          .in_ready (ready[i]),
          .in_data  (data[i]),
          .out_valid(valid[i+1]),
          .out_ready(ready[i+1]),
          .out_data (data[i+1])
      );
    end
  end
  // endregion: body

endmodule
