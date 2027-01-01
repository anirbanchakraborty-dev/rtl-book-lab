// The good FIFO and a mutated one get the same inputs. The outputs must agree
// wherever a user may look at them.
module same_fifo (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic good_ready, good_valid, other_ready, other_valid;
  logic [7:0] good_data, other_data;
  logic [3:0] good_count, other_count;

  fifo good (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (good_ready),
      .in_data  (in_data),
      .out_valid(good_valid),
      .out_ready(out_ready),
      .out_data (good_data),
      .count    (good_count)
  );

  mutated other (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (other_ready),
      .in_data  (in_data),
      .out_valid(other_valid),
      .out_ready(out_ready),
      .out_data (other_data),
      .count    (other_count)
  );

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  // listing:property
  always_comb begin
    assume (started || rst);
    if (started) begin
      same_ready : assert (good_ready == other_ready);
      same_valid : assert (good_valid == other_valid);
      same_count : assert (good_count == other_count);
      same_data : assert (!good_valid || good_data == other_data);
    end
  end
  // end:property

endmodule
