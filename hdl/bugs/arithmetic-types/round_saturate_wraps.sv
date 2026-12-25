module round_saturate (
    input  logic signed [19:0] value,
    output logic signed [ 7:0] y
);

  // listing:body
  logic signed [20:0] raised;
  logic signed [13:0] near;

  assign raised = 21'(value) + 21'sd64;
  assign near = 14'(raised >>> 7);

  assign y = near[7:0];
  // end:body

endmodule
