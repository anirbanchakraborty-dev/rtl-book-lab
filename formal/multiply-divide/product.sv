// Every product that is offered belongs to the numbers that were taken.
module product #(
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
  logic [2*WIDTH-1:0] p;

  serial_multiplier #(
      .WIDTH(WIDTH)
  ) dut (
      .clk        (clk),
      .rst        (rst),
      .in_valid   (in_valid),
      .in_ready   (in_ready),
      .in_a       (in_a),
      .in_b       (in_b),
      .out_valid  (out_valid),
      .out_ready  (out_ready),
      .out_product(p)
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
    if (started && out_valid) assert (p == a * b);
  end
  // end:property

endmodule
