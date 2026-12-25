module round_saturate (
    input  logic signed [19:0] value,
    output logic signed [ 7:0] y
);

  // listing:body
  logic signed [20:0] raised;
  logic signed [13:0] near;

  assign raised = 21'(value) + 21'sd64;
  assign near   = 14'(raised >>> 7);

  always_comb begin
    if (near > 14'sd127) y = 8'h7F;
    else if (near < -14'sd128) y = 8'h80;
    else y = near[7:0];
  end
  // end:body

endmodule
