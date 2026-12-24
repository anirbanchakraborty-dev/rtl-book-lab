module decade_counter_props (
    input logic clk,
    input logic rst,
    input logic en
);

  logic [3:0] count;
  logic       started = 1'b0;

  decade_counter dut (
      .clk  (clk),
      .rst  (rst),
      .en   (en),
      .count(count)
  );

  always_ff @(posedge clk) begin
    started <= 1'b1;
    if (!started) assume (rst);
    if (started) assert (count <= 4'd9);
  end

endmodule
