module majority_nand (
    input  logic a,
    input  logic b,
    input  logic c,
    output logic y
);

  logic ab_n, ac_n, bc_n;

  assign ab_n = ~(a & b);
  assign ac_n = ~(a & c);
  assign bc_n = ~(b & a);
  assign y    = ~(ab_n & ac_n & bc_n);

endmodule
