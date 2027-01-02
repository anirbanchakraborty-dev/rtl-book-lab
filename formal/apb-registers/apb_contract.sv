// The rules of one APB connection. The side under check has to keep its own rules,
// and it relies on the rules of the other side.
module apb_contract #(
    parameter bit REQUESTER = 1'b0,
    parameter int LIMIT     = 1
) (
    input logic        clk,
    input logic        rst,
    input logic        psel,
    input logic        penable,
    input logic        pwrite,
    input logic [ 7:0] paddr,
    input logic [31:0] pwdata,
    input logic [ 3:0] pstrb,
    input logic        pready,
    input logic        pslverr
);

  // The register `waited` counts to 255 and then starts again.
  if (LIMIT > 255) $error("LIMIT has to be 255 or less");

  // listing:rules
  logic        after_reset = 1'b0;
  logic        unfinished = 1'b0;
  logic [ 7:0] waited = '0;
  logic        was_write;
  logic [ 7:0] was_address;
  logic [31:0] was_data;
  logic [ 3:0] was_strobe;

  always_ff @(posedge clk) begin
    after_reset <= rst;
    unfinished  <= !rst && psel && !(penable && pready);
    waited      <= !rst && psel && penable && !pready ? waited + 1'b1 : '0;
    was_write   <= pwrite;
    was_address <= paddr;
    was_data    <= pwdata;
    was_strobe  <= pstrb;
  end

  wire quiet_after_reset = !after_reset || !psel;
  wire enable_second = rst || !psel || penable == unfinished;
  wire select_stays = rst || !unfinished || psel;
  wire request_stays = rst || !unfinished
      || (pwrite == was_write && paddr == was_address && pstrb == was_strobe);
  wire data_stays = rst || !unfinished || !pwrite || pwdata == was_data;
  wire read_without_strobe = rst || !psel || pwrite || pstrb == '0;

  wire ends_in_time = rst || !(psel && penable) || pready || waited < LIMIT;
  wire error_at_the_end = rst || !pslverr || (psel && penable && pready);
  // end:rules

  // listing:sides
  generate
    if (REQUESTER) begin : requester_side
      always_comb begin
        assert (quiet_after_reset);
        assert (enable_second);
        assert (select_stays);
        assert (request_stays);
        assert (data_stays);
        assert (read_without_strobe);
        assume (ends_in_time);
        assume (error_at_the_end);
      end
    end else begin : completer_side
      always_comb begin
        assume (quiet_after_reset);
        assume (enable_second);
        assume (select_stays);
        assume (request_stays);
        assume (data_stays);
        assume (read_without_strobe);
        assert (ends_in_time);
        assert (error_at_the_end);
      end
    end
  endgenerate
  // end:sides

endmodule
