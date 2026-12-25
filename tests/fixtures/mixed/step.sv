module step #(
    parameter int WIDTH = 8,
    parameter int STEP  = 1
) (
    input  logic             clk,
    input  logic [WIDTH-1:0] a,
    output logic [WIDTH-1:0] y
);

  always_ff @(posedge clk) y <= a + WIDTH'(STEP);

endmodule
