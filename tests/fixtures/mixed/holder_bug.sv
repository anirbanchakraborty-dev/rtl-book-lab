module holder (
    input  logic       clk,
    input  logic [3:0] a,
    output logic [3:0] y
);

  step inner (
      .clk(clk),
      .a  (~a),
      .y  (y)
  );

endmodule
