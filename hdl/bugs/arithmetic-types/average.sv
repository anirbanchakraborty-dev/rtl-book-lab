module average (
    input  logic signed [7:0] a,
    input  logic signed [7:0] b,
    output logic signed [7:0] y
);

  // listing:body
  assign y = (a + b) >>> 1;
  // end:body

endmodule
