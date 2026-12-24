module multiply_accumulate #(
    parameter int WIDTH     = 8,
    parameter int STAGES    = 4,
    parameter int SUM_WIDTH = 20
) (
    input  logic                 clk,
    input  logic                 rst,
    input  logic                 in_valid,
    output logic                 in_ready,
    input  logic [    WIDTH-1:0] in_a,
    input  logic [    WIDTH-1:0] in_b,
    input  logic                 in_last,
    output logic                 out_valid,
    input  logic                 out_ready,
    output logic [SUM_WIDTH-1:0] out_sum
);

  logic product_valid, product_ready, product_last;
  logic [2*WIDTH-1:0] product;

  pipelined_multiplier #(
      .WIDTH (WIDTH),
      .STAGES(STAGES)
  ) multiplier (
      .clk        (clk),
      .rst        (rst),
      .in_valid   (in_valid),
      .in_ready   (in_ready),
      .in_a       (in_a),
      .in_b       (in_b),
      .in_last    (in_last),
      .out_valid  (product_valid),
      .out_ready  (product_ready),
      .out_product(product),
      .out_last   (product_last)
  );

  // listing:accumulate
  logic first, take;
  logic [SUM_WIDTH-1:0] sum, late;

  assign product_ready = !out_valid || out_ready;
  assign take          = product_valid && product_ready;
  assign sum           = (first ? '0 : late) + SUM_WIDTH'(product);

  always_ff @(posedge clk) begin
    if (rst) begin
      first     <= 1'b1;
      out_valid <= 1'b0;
    end else if (product_ready) begin
      out_valid <= take && product_last;
      if (take) first <= product_last;
    end
    if (take) late <= out_sum;  // the fault
    if (take) out_sum <= sum;
  end
  // end:accumulate

endmodule
