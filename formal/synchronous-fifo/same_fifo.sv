// Both FIFOs get the same inputs. Whatever these are, the outputs must agree.
// A small FIFO of four words keeps the proof short.
module same_fifo (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [1:0] in_data,
    input logic       out_ready
);

  logic a_ready, a_valid, b_ready, b_valid;
  logic [1:0] a_data, b_data;
  logic [2:0] a_count, b_count;

  fifo_count #(
      .ADDR_BITS(2),
      .WIDTH    (2)
  ) a (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (a_ready),
      .in_data  (in_data),
      .out_valid(a_valid),
      .out_ready(out_ready),
      .out_data (a_data),
      .count    (a_count)
  );
  fifo #(
      .ADDR_BITS(2),
      .WIDTH    (2)
  ) b (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (b_ready),
      .in_data  (in_data),
      .out_valid(b_valid),
      .out_ready(out_ready),
      .out_data (b_data),
      .count    (b_count)
  );

  // listing:property
  // The first clock edge finds the reset active.
  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  // After it the outputs agree. The data only counts while it is valid.
  always_comb
    if (started) begin
      assert (a_ready == b_ready);
      assert (a_valid == b_valid);
      assert (a_count == b_count);
      if (a_valid) assert (a_data == b_data);
    end
  // end:property

endmodule
