module choose (
    input  logic a,
    input  logic b,
    input  logic pick,
    output logic y
);
  always_comb begin
    if (pick) y = b;
    else y = a;
  end
endmodule
