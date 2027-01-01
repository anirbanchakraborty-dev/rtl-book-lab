// The rules of one AXI4-Lite channel. CHECK 1 proves them, CHECK 0 takes them for granted.
// listing:channel
module axil_channel #(
    parameter int WIDTH = 8,
    parameter bit CHECK = 1'b1
) (
    input logic             clk,
    input logic             rst,
    input logic             valid,
    input logic             ready,
    input logic [WIDTH-1:0] values
);

  logic after_reset = 1'b0;
  logic was_waiting = 1'b0;
  logic [WIDTH-1:0] was_values;

  always_ff @(posedge clk) begin
    after_reset <= rst;
    was_waiting <= !rst && valid && !ready;
    was_values  <= values;
  end

  wire quiet_after_reset = !after_reset || !valid;
  wire offer_stays = !was_waiting || (valid && values == was_values);

  if (CHECK) begin : g_check
    always_comb begin
      assert (quiet_after_reset);
      assert (offer_stays);
    end
  end else begin : g_assume
    always_comb begin
      assume (quiet_after_reset);
      assume (offer_stays);
    end
  end

endmodule
// end:channel
