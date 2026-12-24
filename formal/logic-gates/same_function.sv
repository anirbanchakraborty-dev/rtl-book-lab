module same_function (
    input logic a,
    input logic b,
    input logic c
);

  logic y_sop, y_nand;

  majority_sop sop (
      .a(a),
      .b(b),
      .c(c),
      .y(y_sop)
  );
  majority_nand nands (
      .a(a),
      .b(b),
      .c(c),
      .y(y_nand)
  );

  always_comb assert (y_sop == y_nand);

endmodule
