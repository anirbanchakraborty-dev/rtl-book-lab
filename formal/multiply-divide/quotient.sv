// Quotient and remainder belong to the numbers that were taken.
module quotient #(
    parameter int WIDTH = 4
) (
    input logic             clk,
    input logic             rst,
    input logic             in_valid,
    input logic [WIDTH-1:0] in_a,
    input logic [WIDTH-1:0] in_b,
    input logic             out_ready
);

  logic in_ready, out_valid;
  logic [WIDTH-1:0] q;
  logic [WIDTH-1:0] r;

  serial_divider #(
      .WIDTH(WIDTH)
  ) dut (
      .clk          (clk),
      .rst          (rst),
      .in_valid     (in_valid),
      .in_ready     (in_ready),
      .in_a         (in_a),
      .in_b         (in_b),
      .out_valid    (out_valid),
      .out_ready    (out_ready),
      .out_quotient (q),
      .out_remainder(r)
  );

  // listing:property
  // The numbers that the design has taken.
  logic [WIDTH-1:0] a, b;

  always_ff @(posedge clk) begin
    if (in_valid && in_ready) begin
      a <= in_a;
      b <= in_b;
    end
  end

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  always_comb begin
    if (!started) assume (rst);
    if (started && out_valid && b != 0) begin
      assert (q * b + {{WIDTH{1'b0}}, r} == {{WIDTH{1'b0}}, a});
      assert (r < b);
    end
  end
  // end:property

endmodule
