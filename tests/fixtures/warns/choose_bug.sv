module choose (
    input  logic a,
    input  logic b,
    input  logic pick,
    output logic y
);
  // This makes a latch. The lint warning for it stops an ordinary build.
  always @* begin
    if (pick) y = b;
  end
endmodule
