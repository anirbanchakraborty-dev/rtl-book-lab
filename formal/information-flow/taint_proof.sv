// Only the code is marked as secret. The time of the answer must never carry that mark.
module taint_proof (
    input logic        clk,
    input logic        rst,
    input logic [15:0] code,
    input logic        start,
    input logic [15:0] guess
);

  // listing:property
  logic busy, done, opened;
  logic busy_t, done_t, opened_t;

  lock_taint dut (.code_t(16'hffff), .clk_t(1'b0), .rst_t(1'b0), .start_t(1'b0), .guess_t(16'h0000), .*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  always_comb begin
    assume (started || rst);
    if (started) begin
      busy_is_clean : assert (!busy_t);
      done_is_clean : assert (!done_t);
`ifdef ANSWER
      opened_is_clean : assert (!opened_t);
`endif
    end
  end
  // end:property

endmodule
