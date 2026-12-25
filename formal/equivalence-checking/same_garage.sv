// Two garage counters get the same inputs, and their outputs have to agree.
module same_garage #(
    parameter bit HELPER = 1
) (
    input logic clk,
    input logic rst,
    input logic enter,
    input logic leave
);
  logic [3:0] cars, cars_early;
  logic full, full_early;

  garage first (
      .clk  (clk),
      .rst  (rst),
      .enter(enter),
      .leave(leave),
      .cars (cars),
      .full (full)
  );
  garage_early second (
      .clk  (clk),
      .rst  (rst),
      .enter(enter),
      .leave(leave),
      .cars (cars_early),
      .full (full_early)
  );

  // The first clock edge finds the reset active.
  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  // listing:rules
  always_comb begin
    if (started) begin
      same_cars : assert (cars == cars_early);
      same_full : assert (full == full_early);
    end
  end
  // end:rules

  // listing:helper
  always_comb begin
    if (started && HELPER) in_range : assert (cars <= 12);
  end
  // end:helper
endmodule
