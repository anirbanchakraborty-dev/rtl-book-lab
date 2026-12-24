// A 2-bit counter with a synchronous reset and an enable.
module counter (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    output logic [1:0] count
);
  always_ff @(posedge clk) begin
    if (rst) count <= 2'd0;
    else if (en) count <= count + 2'd1;
  end
endmodule
