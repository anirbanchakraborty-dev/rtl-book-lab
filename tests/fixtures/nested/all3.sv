module all3 (
    input  logic a,
    input  logic b,
    input  logic c,
    output logic y
);
  logic ab;

  both first (
      .a(a),
      .b(b),
      .y(ab)
  );
  both second (
      .a(ab),
      .b(c),
      .y(y)
  );
endmodule
