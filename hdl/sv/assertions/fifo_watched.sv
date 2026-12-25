module fifo_watched #(
    parameter int ADDR_BITS = 3,
    parameter int WIDTH     = 8
) (
    input  logic               clk,
    input  logic               rst,
    input  logic               in_valid,
    output logic               in_ready,
    input  logic [  WIDTH-1:0] in_data,
    output logic               out_valid,
    input  logic               out_ready,
    output logic [  WIDTH-1:0] out_data,
    output logic [ADDR_BITS:0] count
);

  fifo_checked #(
      .ADDR_BITS(ADDR_BITS),
      .WIDTH(WIDTH)
  ) fifo (
      .clk(clk),
      .rst(rst),
      .in_valid(in_valid),
      .in_ready(in_ready),
      .in_data(in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data(out_data),
      .count(count)
  );

  // listing:checkers
  handshake_checks #(
      .WIDTH(WIDTH)
  ) input_side (
      .clk  (clk),
      .rst  (rst),
      .valid(in_valid),
      .ready(in_ready),
      .data (in_data)
  );

  handshake_checks #(
      .WIDTH(WIDTH)
  ) output_side (
      .clk  (clk),
      .rst  (rst),
      .valid(out_valid),
      .ready(out_ready),
      .data (out_data)
  );
  // end:checkers

endmodule
