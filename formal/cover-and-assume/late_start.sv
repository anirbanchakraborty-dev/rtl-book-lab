// Holds the reset in the first step of the VHDL counter with its contract.
module late_start (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic started = 1'b0;

  always_ff @(posedge clk) started <= 1'b1;

  always_comb if (!started) assume (rst);

  late_with_contract dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (),
      .in_data  (in_data),
      .out_valid(),
      .out_ready(out_ready),
      .out_data ()
  );

endmodule
