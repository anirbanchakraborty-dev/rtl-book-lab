// Planted fault: the two inputs are on the wrong gates, so s resets and r sets.
module sr_latch (
    input  logic s,
    input  logic r,
    output logic q,
    output logic q_n
);

  assign q   = ~(s | q_n);
  assign q_n = ~(r | q);

endmodule
