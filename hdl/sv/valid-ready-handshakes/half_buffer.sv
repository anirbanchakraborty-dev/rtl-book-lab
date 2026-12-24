module half_buffer #(
    parameter int WIDTH = 8
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data
);

  // region: body
  assign in_ready = !out_valid;

  always_ff @(posedge clk) begin
    if (rst) out_valid <= 1'b0;
    else if (out_valid) out_valid <= !out_ready;
    else out_valid <= in_valid;
    if (in_ready) out_data <= in_data;
  end
  // endregion: body

endmodule
