module sr_latch (
    input  logic s,
    input  logic r,
    output logic q,
    output logic q_n
);

  assign q   = ~(r | q_n);
  assign q_n = ~(s | q);

endmodule
