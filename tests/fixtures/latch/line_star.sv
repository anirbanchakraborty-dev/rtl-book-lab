// The same circuit in the older form, for which Yosys only warns.
module line_star (
    input  logic [1:0] a,
    output logic [3:0] y
);
  always @* y[a] = 1'b1;
endmodule
