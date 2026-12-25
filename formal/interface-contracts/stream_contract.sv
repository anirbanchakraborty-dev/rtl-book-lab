// The contract of one valid-ready connection. The side under check has to keep its own rules,
// and it relies on the rules of the other side.
module stream_contract #(
    parameter int WIDTH    = 8,
    parameter bit SOURCE   = 1'b1,
    parameter int PATIENCE = 0
) (
    input logic             clk,
    input logic             rst,
    input logic             valid,
    input logic             ready,
    input logic [WIDTH-1:0] data
);

  // listing:rules
  logic             after_reset = 1'b0;
  logic             waiting = 1'b0;
  logic [WIDTH-1:0] offered;
  logic [      7:0] refused = '0;

  always_ff @(posedge clk) begin
    after_reset <= rst;
    waiting     <= !rst && valid && !ready;
    offered     <= data;
    refused     <= !rst && valid && !ready ? refused + 1'b1 : '0;
  end

  logic quiet_after_reset;
  logic offer_stays;
  logic word_stays;
  logic taken_in_time;
  logic taken_late;

  assign quiet_after_reset = rst || !after_reset || !valid;
  assign offer_stays       = rst || !waiting || valid;
  assign word_stays        = rst || !waiting || data == offered;
  assign taken_in_time     = rst || !valid || ready || int'(refused) + 1 < PATIENCE;
  assign taken_late        = !rst && valid && ready && int'(refused) + 1 == PATIENCE;
  // end:rules

  // listing:sides
  if (SOURCE) begin : g_source
    always_comb begin
      source_is_quiet : assert (quiet_after_reset);
      source_keeps_offer : assert (offer_stays);
      source_keeps_word : assert (word_stays);
      if (PATIENCE > 0) assume (taken_in_time);
    end
  end else begin : g_sink
    always_comb begin
      assume (quiet_after_reset);
      assume (offer_stays);
      assume (word_stays);
      if (PATIENCE > 0) begin
        sink_takes_in_time : assert (taken_in_time);
        taken_at_the_limit : cover (taken_late);
      end
    end
  end
  // end:sides

  // The register `refused` counts to 255 and then starts again.
  if (PATIENCE > 255) $error("PATIENCE has to be 255 or less");

endmodule
