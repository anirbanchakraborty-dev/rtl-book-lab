// After a word that was sent after a clear, no older word comes out, and no word comes out twice.
module old_words (
    input logic in_clk,
    input logic in_rst,
    input logic clear,
    input logic in_valid,
    input logic out_clk,
    input logic out_rst,
    input logic out_ready
);

  logic in_ready, out_valid;
  logic [1:0] in_data, out_data;

  clearable_fifo #(
      .ADDR_BITS(2),
      .WIDTH    (2)
  ) dut (
      .*
  );

  logic ready_to_start;
  reset_time both (.*);

  // listing:property
  (* anyseq *) logic choose, pick;
  logic cleared = 1'b0, marked = 1'b0;
  logic new_taken = 1'b0, mark_taken = 1'b0;

  // Bit 1 says that the word was sent after the chosen clear. Bit 0 marks a single word.
  assign in_data = {cleared, pick && !marked};

  always_ff @(posedge in_clk) begin
    if (!in_rst && clear && choose) cleared <= 1'b1;
    if (!in_rst && in_valid && in_ready && in_data[0]) marked <= 1'b1;
  end

  always_ff @(posedge out_clk) begin
    if (!out_rst && out_valid && out_ready) begin
      if (out_data[1]) new_taken <= 1'b1;
      if (out_data[0]) mark_taken <= 1'b1;
    end
  end

  always @($global_clock) begin
    if (!ready_to_start) assume (in_rst && out_rst);
    else begin
      assume (!$rose(in_rst) && !$rose(out_rst));
      if (!out_rst && out_valid) begin
        nothing_old : assert (out_data[1] || !new_taken);
        never_twice : assert (!out_data[0] || !mark_taken);
      end
    end
  end
  // end:property
endmodule
