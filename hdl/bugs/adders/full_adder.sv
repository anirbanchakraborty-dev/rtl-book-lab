module full_adder (
    input  logic a,
    input  logic b,
    input  logic cin,
    output logic sum,
    output logic cout
);

  logic partial;
  logic carry_ab;
  logic carry_in;

  half_adder first (
      .a    (a),
      .b    (b),
      .sum  (partial),
      .carry(carry_ab)
  );

  half_adder second (
      .a    (partial),
      .b    (cin),
      .sum  (sum),
      .carry(carry_in)
  );

  assign cout = carry_ab & carry_in;

endmodule
