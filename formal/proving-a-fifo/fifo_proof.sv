// One of the three FIFOs with the rules at its ports. DESIGN says which one.
module fifo_proof #(
    parameter int DESIGN    = 0,
    parameter int ADDR_BITS = 2,
    parameter int WIDTH     = 8
) (
    input logic             clk,
    input logic             rst,
    input logic             in_valid,
    input logic [WIDTH-1:0] in_data,
    input logic             out_ready,
    input logic             choose
);

  logic               in_ready;
  logic               out_valid;
  logic [  WIDTH-1:0] out_data;
  logic [ADDR_BITS:0] count;

  // listing:designs
  if (DESIGN == 0) begin : g_fifo
    fifo #(
        .ADDR_BITS(ADDR_BITS),
        .WIDTH(WIDTH)
    ) dut (
        .*
    );
  end else if (DESIGN == 1) begin : g_fifo_count
    fifo_count #(
        .ADDR_BITS(ADDR_BITS),
        .WIDTH(WIDTH)
    ) dut (
        .*
    );
  end else begin : g_fifo_ram
    fifo_ram #(
        .ADDR_BITS(ADDR_BITS),
        .WIDTH(WIDTH)
    ) dut (
        .*
    );
  end

  fifo_rules #(
      .ADDR_BITS(ADDR_BITS),
      .WIDTH(WIDTH)
  ) rules (
      .*
  );
  // end:designs

  stream_contract #(
      .WIDTH (WIDTH),
      .SOURCE(1'b1)
  ) words (
      .clk  (clk),
      .rst  (rst),
      .valid(out_valid),
      .ready(out_ready),
      .data (out_data)
  );

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

`ifdef NOBODY_CHOSEN
  always_comb assume (!choose);
`endif

endmodule
