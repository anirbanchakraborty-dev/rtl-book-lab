// For proofs only: if `d` changed in the step before the clock edge, the solver chooses what is stored.
module synchronizer #(
    parameter int STAGES = 2
) (
    input  logic clk,
    input  logic rst,
    input  logic d,
    output logic q
);

  // listing:doubt
  (* anyseq *) logic coin;
  logic earlier;
  logic [STAGES:1] chain;

  always_ff @($global_clock) earlier <= d;

  always_ff @(posedge clk) begin
    if (rst) chain <= '0;
    else chain <= STAGES'({chain, coin ? earlier : d});
  end

  assign q = chain[STAGES];
  // end:doubt

endmodule
