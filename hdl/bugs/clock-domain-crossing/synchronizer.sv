module synchronizer #(
    parameter int STAGES = 2
) (
    input  logic clk,
    input  logic rst,
    input  logic d,
    output logic q
);

  logic [STAGES:1] chain;

  always_ff @(posedge clk) begin
    if (rst) chain <= '0;
    else chain <= STAGES'({chain, d});
  end

  assign q = chain[1];  // the fault

endmodule
