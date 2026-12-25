// Counts through nine slots, 0 to 8, and starts again at 0.
module slot_counter (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    output logic [3:0] slot
);

  // listing:body
  always_ff @(posedge clk) begin
    if (rst) begin
      slot <= '0;
    end else if (en) begin
      slot <= (slot == 4'd8) ? '0 : slot + 1'b1;
    end
  end
  // end:body

endmodule
