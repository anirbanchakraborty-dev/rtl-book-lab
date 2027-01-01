// The timer itself: counts down from the period to zero, says so, and starts again.
module timer_core (
    input  logic        clk,
    input  logic        rst,
    input  logic        enable,
    input  logic [15:0] period,
    output logic [15:0] count,
    output logic        expire
);

  // listing:core
  assign expire = enable && count == 0;

  always_ff @(posedge clk) begin
    if (rst) count <= 16'hffff;
    else if (!enable || expire) count <= period;
    else count <= count - 1'b1;
  end
  // end:core

endmodule
