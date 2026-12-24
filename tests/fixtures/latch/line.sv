// Line a is set and no line is ever cleared, so every line keeps its old value.
module line (
    input  logic [1:0] a,
    output logic [3:0] y
);
  always_comb y[a] = 1'b1;
endmodule
