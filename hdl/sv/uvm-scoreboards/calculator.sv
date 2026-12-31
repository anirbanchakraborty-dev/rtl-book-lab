// A calculator that answers a sum at once and a product nine clocks later. Each question has a
// label, and the answer brings it back, because a later sum may overtake an earlier product.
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
  logic [ 3:0] mul_label;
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
  assign show_sum  = in_valid && !in_times && (kept || !mul_done);
  assign in_ready  = in_times ? mul_ready : show_sum && out_ready;
  assign out_valid = show_sum || mul_done;
  assign out_label = show_sum ? in_label : mul_label;
  assign out_value = show_sum ? 16'(in_a) + 16'(in_b) : product;

  always_ff @(posedge clk) begin
    if (rst) kept <= 1'b0;
    else kept <= show_sum && !out_ready;
    if (in_valid && in_times && mul_ready) mul_label <= in_label;
  end
  // end:body

endmodule
