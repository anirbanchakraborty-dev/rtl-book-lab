module bitwise_crossing #(
    parameter int WIDTH  = 4,
    parameter int STAGES = 2
) (
    input  logic             clk,
    input  logic             rst,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q
);

  // listing:body
  for (genvar i = 0; i < WIDTH; i++) begin : each
    synchronizer #(
        .STAGES(STAGES)
    ) one_bit (
        .clk(clk),
        .rst(rst),
        .d  (d[i]),
        .q  (q[i])
    );
  end
  // end:body

endmodule
