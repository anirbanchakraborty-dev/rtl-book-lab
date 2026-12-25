// Holds the reset in the first step of the VHDL counter with its PSL rules, and adds a rule about the reset.
module start_with_reset (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic in_ready;
  logic fresh;
  logic started = 1'b0;

  always_ff @(posedge clk) begin
    started <= 1'b1;
    fresh   <= rst;
  end

  always_comb begin
    if (!started) assume (rst);
    if (started && !rst && fresh) begin
      ready_after_reset : assert (in_ready);
    end
  end

  ones_with_psl dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(),
      .out_ready(out_ready),
      .out_data ()
  );

endmodule
