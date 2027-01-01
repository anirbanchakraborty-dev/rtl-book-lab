// Planted bug: only four bits of the counter count, which is enough for every divisor up to 16.
// Sixteen ticks for each bit: one tick after every `divisor` clock cycles.
module uart_ticks (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] divisor,
    output logic        tick
);

  logic [15:0] count;

  assign tick = 17'(count) + 17'd1 >= 17'(divisor);

  // listing:short
  always_ff @(posedge clk) begin
    if (rst || tick) count <= '0;
    else count[3:0] <= count[3:0] + 1'b1;
  end
  // end:short

endmodule
