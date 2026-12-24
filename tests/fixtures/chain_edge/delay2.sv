module delay2 (
    input  logic       clk,
    input  logic [7:0] d,
    output logic [7:0] q
);

  logic [7:0] middle;

  always_ff @(negedge clk) middle <= d;

  always_ff @(posedge clk) q <= middle;

endmodule
