// The count never moves while the enable and the reset are low.
module counter_props (
    input logic clk,
    input logic rst,
    input logic en
);
  logic [1:0] count;
  logic       started = 1'b0;

  counter dut (
      .clk  (clk),
      .rst  (rst),
      .en   (en),
      .count(count)
  );

  always_ff @(posedge clk) begin
    started <= 1'b1;
    if (started && !$past(rst) && !$past(en)) assert (count == $past(count));
  end
endmodule
