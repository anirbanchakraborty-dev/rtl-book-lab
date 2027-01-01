// The ticks for every divisor: the distance between two of them, counted from outside.
module ticks_proof (
    input logic        clk,
    input logic        rst,
    input logic [15:0] divisor
);

  logic tick;
  logic [15:0] count;  // inside the design; the script gives it a port
  uart_ticks ticks (.*);

  logic started = 1'b0;

  // listing:rules
  logic [16:0] cycles;  // since the last tick or reset, with this one included

  always_ff @(posedge clk) begin
    started <= 1'b1;
    if (rst || tick) cycles <= 17'd1;
    else cycles <= cycles + 1'b1;
  end

  wire never_early = !tick || cycles >= 17'(divisor);
  wire never_late = tick || cycles < 17'(divisor);
  wire same_count = cycles == 17'(count) + 1'b1;  // the helper
  // end:rules

  always_comb begin
    if (!started) assume (rst);
    if (started && !rst) begin
      assert (never_early);
      assert (never_late);
      assert (same_count);
    end
  end

endmodule
