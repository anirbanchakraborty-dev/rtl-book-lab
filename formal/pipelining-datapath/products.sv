// Every product belongs to its own pair, however often either side pauses.
module products (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [3:0] in_a,
    input logic [3:0] in_b,
    input logic       in_last,
    input logic       out_ready
);

  localparam int STAGES = 2;

  logic in_ready, out_valid, out_last;
  logic [7:0] out_product;

  pipelined_multiplier #(
      .WIDTH (4),
      .STAGES(STAGES)
  ) dut (
      .*
  );

  // listing:property
  logic [STAGES:1] valid, last;
  logic [STAGES:1][7:0] product;

  always_ff @(posedge clk) begin
    if (rst) valid <= '0;
    else if (in_ready) begin
      valid   <= {valid[STAGES-1:1], in_valid};
      last    <= {last[STAGES-1:1], in_last};
      product <= {product[STAGES-1:1], 8'(in_a) * 8'(in_b)};
    end
  end

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  always_comb begin
    if (!started) assume (rst);
    if (started) begin
      assert (out_valid == valid[STAGES]);
      if (out_valid) begin
        assert (out_product == product[STAGES]);
        assert (out_last == last[STAGES]);
      end
    end
  end
  // end:property

endmodule
