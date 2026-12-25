// The joint of the two streams between its three contracts.
module merge_proof #(
    parameter int FIRST = 23,
    parameter int WORDS = 12
) (
    input logic            clk,
    input logic            rst,
    input logic [1:0]      in_valid,
    input logic [1:0][7:0] in_data,
    input logic            out_ready
);

  logic [1:0] in_ready;
  logic       out_valid;
  logic [7:0] out_data;

  merge_two dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data)
  );

  // listing:contracts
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
      .SOURCE  (1'b1),
      .PATIENCE(WORDS)
  ) words (
      .clk  (clk),
      .rst  (rst),
      .valid(out_valid),
      .ready(out_ready),
      .data (out_data)
  );
  // end:contracts

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

endmodule
