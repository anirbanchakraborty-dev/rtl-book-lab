module average (
    input  logic signed [7:0] a,
    input  logic signed [7:0] b,
    output logic signed [7:0] y
);

  // listing:body
  logic signed [8:0] sum;

  assign sum = 9'(a) + 9'(b);
  assign y   = 8'(sum >>> 1);
  // end:body

endmodule
