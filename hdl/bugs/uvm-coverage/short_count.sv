// Planted bug: the sums that overtake a product are counted with three bits, so eight count as none.
// The label of a product is worked out from that count, which also needs labels given in order.
module calculator (
    input  logic        clk,
    input  logic        rst,
    input  logic        in_valid,
    output logic        in_ready,
    input  logic [ 3:0] in_label,
    input  logic        in_times,
    input  logic [ 7:0] in_a,
    input  logic [ 7:0] in_b,
    output logic        out_valid,
    input  logic        out_ready,
    output logic [ 3:0] out_label,
    output logic [15:0] out_value
);

  // listing:body
  logic mul_ready, mul_done;
  logic [15:0] product;
  logic [ 3:0] mul_label, last_label;
  logic [ 2:0] sums;
  logic kept, show_sum;

  serial_multiplier #(
      .WIDTH(8)
  ) multiplier (
      .clk        (clk),
      .rst        (rst),
      .in_valid   (in_valid && in_times),
      .in_ready   (mul_ready),
      .in_a       (in_a),
      .in_b       (in_b),
      .out_valid  (mul_done),
      .out_ready  (out_ready && !show_sum),
      .out_product(product)
  );

  // A finished product goes first, unless a sum was already on offer in the last clock.
  // The label of the product is worked out from the latest label and the sums accepted since.
  assign mul_label = last_label - {1'b0, sums};
  assign show_sum  = in_valid && !in_times && (kept || !mul_done);
  assign in_ready  = in_times ? mul_ready : show_sum && out_ready;
  assign out_valid = show_sum || mul_done;
  assign out_label = show_sum ? in_label : mul_label;
  assign out_value = show_sum ? 16'(in_a) + 16'(in_b) : product;

  always_ff @(posedge clk) begin
    if (rst) kept <= 1'b0;
    else kept <= show_sum && !out_ready;
    if (in_valid && in_ready) begin
      last_label <= in_label;
      sums       <= in_times ? 3'd0 : sums + 3'd1;
    end
  end
  // end:body

endmodule
