module async_fifo #(
    parameter int ADDR_BITS = 3,
    parameter int WIDTH     = 8,
    parameter int STAGES    = 2
) (
    input  logic             in_clk,
    input  logic             in_rst,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    input  logic             out_clk,
    input  logic             out_rst,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data
);

  localparam int DEPTH = 2 ** ADDR_BITS;

  // listing:source
  localparam logic [ADDR_BITS:0] TOP_TWO = (ADDR_BITS + 1)'(3) << (ADDR_BITS - 1);

  logic [WIDTH-1:0] mem[DEPTH];
  logic [ADDR_BITS:0] wr_ptr, wr_gray, wr_gray_seen;
  logic [ADDR_BITS:0] rd_ptr, rd_gray, rd_gray_seen;
  logic write, read;

  // The domain of in_clk
  assign in_ready = wr_gray != (rd_gray_seen ^ TOP_TWO);
  assign write    = in_valid && in_ready;

  gray_counter #(
      .WIDTH(ADDR_BITS + 1)
  ) write_pointer (
      .clk(in_clk),
      .rst(in_rst),
      .enable(write),
      .bin(wr_ptr),
      .gray(wr_gray)
  );

  bitwise_crossing #(
      .WIDTH (ADDR_BITS + 1),
      .STAGES(STAGES)
  ) read_to_in (
      .clk(in_clk),
      .rst(in_rst),
      .d  (rd_gray),
      .q  (rd_gray_seen)
  );

  always_ff @(posedge in_clk) begin
    if (write) mem[wr_ptr[ADDR_BITS-1:0]] <= in_data;
  end
  // end:source

  // listing:sink
  // The domain of out_clk
  assign out_valid = rd_gray != wr_gray_seen;
  assign out_data  = mem[rd_ptr[ADDR_BITS-1:0]];
  assign read      = out_valid && out_ready;

  gray_counter #(
      .WIDTH(ADDR_BITS + 1)
  ) read_pointer (
      .clk(out_clk),
      .rst(out_rst),
      .enable(read),
      .bin(rd_ptr),
      .gray(rd_gray)
  );

  bitwise_crossing #(
      .WIDTH (ADDR_BITS + 1),
      .STAGES(STAGES)
  ) write_to_out (
      .clk(out_clk),
      .rst(out_rst),
      .d  (wr_gray),
      .q  (wr_gray_seen)
  );
  // end:sink

endmodule
