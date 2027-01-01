// An asynchronous FIFO that can be emptied from the side of the source.
module clearable_fifo #(
    parameter int ADDR_BITS = 3,
    parameter int WIDTH     = 8
) (
    input  logic             in_clk,
    input  logic             in_rst,
    input  logic             clear,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    input  logic             out_clk,
    input  logic             out_rst,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data
);

  // listing:clear
  logic ask, asked, answered;
  logic fifo_ready, fifo_valid;

  // The domain of in_clk
  always_ff @(posedge in_clk) begin
    if (in_rst) ask <= 1'b0;
    else if (ask) ask <= !answered;
    else ask <= clear && !answered;
  end

  assign in_ready = fifo_ready && !ask && !answered;

  synchronizer question (
      .clk(out_clk),
      .rst(out_rst),
      .d  (ask),
      .q  (asked)
  );

  synchronizer answer (
      .clk(in_clk),
      .rst(in_rst),
      .d  (asked),
      .q  (answered)
  );

  // The domain of out_clk
  assign out_valid = fifo_valid && !asked;

  async_fifo #(
      .ADDR_BITS(ADDR_BITS),
      .WIDTH    (WIDTH)
  ) words (
      .in_clk   (in_clk),
      .in_rst   (in_rst || answered),
      .in_valid (in_valid && in_ready),
      .in_ready (fifo_ready),
      .in_data  (in_data),
      .out_clk  (out_clk),
      .out_rst  (out_rst || asked),
      .out_valid(fifo_valid),
      .out_ready(out_ready && out_valid),
      .out_data (out_data)
  );
  // end:clear

endmodule
