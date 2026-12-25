// The counter between its two contracts, with the rules about the count itself.
module ones_proof (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic       in_ready;
  logic       out_valid;
  logic [3:0] out_data;

  ones_in_place dut (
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
`ifndef NO_INPUT_CONTRACT
  stream_contract #(
      .SOURCE  (1'b0),
      .PATIENCE(12)
  ) words (
      .clk  (clk),
      .rst  (rst),
      .valid(in_valid),
      .ready(in_ready),
      .data (in_data)
  );
`endif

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
  // end:contracts

  // listing:rules
  logic       started = 1'b0;
  logic       taken = 1'b0;
  logic [7:0] word;

  always_ff @(posedge clk) begin
    started <= 1'b1;
    taken   <= !rst && in_valid && in_ready;
    word    <= in_data;
  end

  always_comb if (!started) assume (rst);

  always_comb begin
    if (taken && !rst) begin
      count_follows : assert (out_valid);
      counts_ones : assert (out_data == 4'($countones(word)));
    end
  end
  // end:rules

endmodule
