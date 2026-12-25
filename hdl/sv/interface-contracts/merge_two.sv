// Joins two streams into one. The first input goes first, but a waiting offer is never exchanged.
module merge_two (
    input  logic            clk,
    input  logic            rst,
    input  logic [1:0]      in_valid,
    output logic [1:0]      in_ready,
    input  logic [1:0][7:0] in_data,
    output logic            out_valid,
    input  logic            out_ready,
    output logic [7:0]      out_data
);

  // listing:body
  logic held;
  logic chosen;
  logic pick;

  assign pick      = held ? chosen : !in_valid[0];
  assign out_valid = in_valid[pick];
  assign out_data  = in_data[pick];

  always_comb begin
    in_ready       = 2'b00;
    in_ready[pick] = out_ready;
  end

  always_ff @(posedge clk) begin
    held   <= !rst && out_valid && !out_ready;
    chosen <= pick;
  end
  // end:body

endmodule
