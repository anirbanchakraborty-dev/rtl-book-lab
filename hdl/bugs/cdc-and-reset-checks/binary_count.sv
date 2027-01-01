// The total crosses as a binary number.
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

  logic [WIDTH-1:0] number;

  always_ff @(posedge in_clk) begin
    if (in_rst) number <= '0;
    else number <= number + WIDTH'(enter);
  end

  bitwise_crossing #(
      .WIDTH(WIDTH)
  ) to_display (
      .clk(out_clk),
      .rst(out_rst),
      .d  (number),  // the fault
      .q  (total)
  );

endmodule
