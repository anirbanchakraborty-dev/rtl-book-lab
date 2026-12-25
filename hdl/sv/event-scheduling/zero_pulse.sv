// The output y is a XOR a, which is always 0. A counter looks for pulses on it.
module zero_pulse (
    input  logic       a,
    output logic       y,
    output logic [7:0] seen
);
  // listing:body
  logic       late;
  logic [7:0] count = 8'd0;

  assign late = a;
  assign y    = a ^ late;

  always_ff @(posedge y) count <= count + 8'd1;

  assign seen = count;
  // end:body
endmodule
