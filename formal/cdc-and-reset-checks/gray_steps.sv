// At most one bit of the code changes in a clock cycle, and only if the counter is enabled.
module gray_steps (
    input logic clk,
    input logic rst,
    input logic enable
);
  localparam int WIDTH = 4;

  logic [WIDTH-1:0] bin, gray;

  gray_counter #(
      .WIDTH(WIDTH)
  ) dut (
      .*
  );

  // listing:property
  logic started = 1'b0;
  logic [WIDTH-1:0] earlier, changed;

  always_ff @(posedge clk) earlier <= gray;
  assign changed = gray ^ earlier;

  always_ff @(posedge clk) begin
    started <= 1'b1;
    if (!started) assume (rst);
    else if (!$past(rst) && !rst) begin
      one_bit : assert ((changed & (changed - 1'b1)) == 0);
      only_if_enabled : assert (changed == 0 || $past(enable));
    end
  end
  // end:property
endmodule
