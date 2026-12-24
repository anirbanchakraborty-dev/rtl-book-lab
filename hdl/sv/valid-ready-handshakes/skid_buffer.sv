module skid_buffer #(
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
  logic             spare_full;
  logic [WIDTH-1:0] spare;
  logic             move;

  assign in_ready = !spare_full;
  assign move     = !out_valid || out_ready;

  always_ff @(posedge clk) begin
    if (rst) begin
      out_valid  <= 1'b0;
      spare_full <= 1'b0;
    end else if (move) begin
      out_valid  <= spare_full || in_valid;
      spare_full <= 1'b0;
    end else if (in_valid) begin
      spare_full <= 1'b1;
    end
    if (move) out_data <= spare_full ? spare : in_data;
    if (in_ready) spare <= in_data;
  end
  // endregion: body

endmodule
