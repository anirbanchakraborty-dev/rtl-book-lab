module choose (
    input  logic a,
    input  logic b,
    input  logic pick,
    output logic y
);
  always_comb begin
    unique case (pick)
      1'b1: y = b;
    endcase
  end
endmodule
