// For simulation only: a synchronizer whose first register is in doubt when `d` has just changed.
module synchronizer #(
    parameter int STAGES = 2
) (
    input  logic clk,
    input  logic rst,
    input  logic d,
    output logic q
);

  // listing:doubt
  localparam real WINDOW = 2.0;  // nanoseconds

  logic [STAGES:1] chain;
  logic now, earlier, taken;
  real  changed;

  always @(d) begin
    earlier = now;
    now     = d;
    changed = $realtime;
  end

  always @(posedge clk) begin
    taken = d;
    if ($realtime - changed < WINDOW && $urandom_range(1) == 1) taken = earlier;
    if (rst) chain <= '0;
    else chain <= STAGES'({chain, taken});
  end

  assign q = chain[STAGES];
  // end:doubt

endmodule
