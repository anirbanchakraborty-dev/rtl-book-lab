// Visitors are counted on one clock, and the total is shown on another.
module count_crossing #(
    parameter int WIDTH = 8
) (
    input  logic             in_clk,
    input  logic             in_rst,
    input  logic             enter,
    input  logic             out_clk,
    input  logic             out_rst,
    output logic [WIDTH-1:0] total
);

  // listing:body
  logic [WIDTH-1:0] code, code_seen;

  gray_counter #(
      .WIDTH(WIDTH)
  ) visitors (
      .clk   (in_clk),
      .rst   (in_rst),
      .enable(enter),
      .bin   (),
      .gray  (code)
  );

  bitwise_crossing #(
      .WIDTH(WIDTH)
  ) to_display (
      .clk(out_clk),
      .rst(out_rst),
      .d  (code),
      .q  (code_seen)
  );

  // Back from the Gray code to a number: each bit is the XOR of all code bits from its place up.
  always_comb begin
    for (int i = 0; i < WIDTH; i++) total[i] = ^(code_seen >> i);
  end
  // end:body

endmodule
