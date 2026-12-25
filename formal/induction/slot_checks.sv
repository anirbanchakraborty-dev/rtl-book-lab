// Two rules about the counter of nine slots. The file that runs the proof chooses between them.
module slot_checks (
    input logic clk,
    input logic rst,
    input logic en
);

  logic [3:0] slot;
  logic       started = 1'b0;

  slot_counter dut (
      .clk (clk),
      .rst (rst),
      .en  (en),
      .slot(slot)
  );

  always_ff @(posedge clk) started <= 1'b1;

  // listing:rules
  always_comb if (!started) assume (rst);

  always_comb begin
    if (started) begin
`ifdef BELOW_NINE
      below_nine : assert (slot <= 4'd8);
`else
      below_ten : assert (slot <= 4'd9);
`endif
    end
  end
  // end:rules

endmodule
