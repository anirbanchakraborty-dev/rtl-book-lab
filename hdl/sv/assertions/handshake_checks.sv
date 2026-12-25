module handshake_checks #(
    parameter int WIDTH = 8
) (
    input logic             clk,
    input logic             rst,
    input logic             valid,
    input logic             ready,
    input logic [WIDTH-1:0] data
);

  // listing:body
  logic waiting;
  logic [WIDTH-1:0] offered;

  always_ff @(posedge clk) begin
    waiting <= !rst && valid && !ready;
    offered <= data;
    if (!rst && waiting) begin
      assert (valid)
      else $error("the offer of %0h was withdrawn", offered);
      assert (!valid || data == offered)
      else $error("the word changed from %0h to %0h while it waited", offered, data);
    end
  end
  // end:body

endmodule
