module direct_multiplier #(
    parameter int WIDTH = 8
) (
    input logic clk,
    input logic rst,
    input logic in_valid,
    output logic in_ready,
    input logic [WIDTH-1:0] in_a,
    input logic [WIDTH-1:0] in_b,
    output logic out_valid,
    input logic out_ready,
    output logic [2*WIDTH-1:0] out_product
);

  // listing:body
  assign in_ready = !out_valid || out_ready;

  always_ff @(posedge clk) begin
    if (rst) out_valid <= 1'b0;
    else if (in_ready) out_valid <= in_valid;
    if (in_ready) out_product <= {{WIDTH{1'b0}}, in_a * in_b};  // BUG: the upper half is lost
  end
  // end:body


endmodule
