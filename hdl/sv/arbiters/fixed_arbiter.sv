module fixed_arbiter #(
    parameter int N = 4
) (
    input  logic [N-1:0] req,
    output logic [N-1:0] grant
);

  // listing:body
  assign grant = req & (~req + 1'b1);
  // end:body

endmodule
