// Sixteen ticks for each bit: one tick after every `divisor` clock cycles.
module uart_ticks (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] divisor,
    output logic        tick
);

  logic [15:0] count;

  // listing:ticks
  assign tick = 17'(count) + 17'd1 >= 17'(divisor);

  always_ff @(posedge clk) begin
    if (rst || tick) count <= '0;
    else count <= count + 1'b1;
  end
  // end:ticks

endmodule
