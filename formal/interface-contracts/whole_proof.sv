// The two blocks joined, with contracts on the outside connections only.
module whole_proof #(
    parameter int FIRST = 23
) (
    input logic            clk,
    input logic            rst,
    input logic [1:0]      in_valid,
    input logic [1:0][7:0] in_data,
    input logic            out_ready
);

  logic [1:0] in_ready;
  logic       out_valid;
  logic [3:0] out_data;

  merged_ones dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data)
  );

  stream_contract #(
      .SOURCE  (1'b0),
      .PATIENCE(FIRST)
  ) first (
      .clk  (clk),
      .rst  (rst),
      .valid(in_valid[0]),
      .ready(in_ready[0]),
      .data (in_data[0])
  );

  stream_contract #(
      .SOURCE(1'b0)
  ) second (
      .clk  (clk),
      .rst  (rst),
      .valid(in_valid[1]),
      .ready(in_ready[1]),
      .data (in_data[1])
  );

  stream_contract #(
      .WIDTH   (4),
      .SOURCE  (1'b1),
      .PATIENCE(4)
  ) counts (
      .clk  (clk),
      .rst  (rst),
      .valid(out_valid),
      .ready(out_ready),
      .data (out_data)
  );

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

endmodule
