// A skid buffer: two places for a word, and no path from ready to ready.
module skid_stage #(
    parameter int WIDTH = 8
) (
    input logic            clk,
    input logic            rst,
          stream_if.sink   upstream,
          stream_if.source downstream
);
  logic             full;
  logic [WIDTH-1:0] word;
  logic             spare_full;
  logic [WIDTH-1:0] spare;
  logic             move;

  // listing:body
  assign upstream.ready   = !spare_full;
  assign downstream.valid = full && downstream.ready;
  assign downstream.data  = word;
  assign move             = !full || downstream.ready;

  always_ff @(posedge clk) begin
    if (rst) begin
      full       <= 1'b0;
      spare_full <= 1'b0;
    end else if (move) begin
      full       <= spare_full || upstream.valid;
      spare_full <= 1'b0;
    end else if (upstream.valid) begin
      spare_full <= 1'b1;
    end
    if (move) word <= spare_full ? spare : upstream.data;
    if (!spare_full) spare <= upstream.data;
  end
  // end:body
endmodule
