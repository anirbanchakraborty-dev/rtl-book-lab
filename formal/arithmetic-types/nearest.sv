module nearest (
    input logic signed [19:0] value
);

  // listing:rules
  logic signed [ 7:0] y;
  logic signed [20:0] steps;
  logic signed [20:0] error;

  round_saturate dut (
      .value(value),
      .y(y)
  );

  assign steps = 21'(y) <<< 7;
  assign error = steps - 21'(value);

  always_comb begin
    if (value >= 16320)
      assert (y == 127);
      else if (value < -16448)
        assert (y == -128);
        else assert (error > -64 && error <= 64);
  end
  // end:rules

endmodule
