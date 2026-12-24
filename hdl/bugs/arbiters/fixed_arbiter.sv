module fixed_arbiter #(
    parameter int N = 4
) (
    input  logic [N-1:0] req,
    output logic [N-1:0] grant
);

  // listing:body
  // The planted fault: a later request replaces an earlier one, so the highest wins.
  always_comb begin
    grant = '0;
    for (int i = 0; i < N; i++)
    if (req[i]) begin
      grant    = '0;
      grant[i] = 1'b1;
    end
  end
  // end:body

endmodule
