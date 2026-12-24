module fifo_ram #(
    parameter int ADDR_BITS = 8,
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

  localparam int DEPTH = 2 ** ADDR_BITS;

  // listing:body
  logic [WIDTH-1:0] mem[DEPTH];
  logic [ADDR_BITS:0] wr_ptr, rd_ptr, waiting;
  logic write, fetch;

  assign waiting  = wr_ptr - rd_ptr;
  assign in_ready = !waiting[ADDR_BITS];
  assign write    = in_valid && in_ready;
  assign fetch    = waiting != 0 && (!out_valid || out_ready);
  assign count    = out_valid ? waiting + 1'b1 : waiting;

  always_ff @(posedge clk) begin
    if (write) mem[wr_ptr[ADDR_BITS-1:0]] <= in_data;
    if (fetch) out_data <= mem[rd_ptr[ADDR_BITS-1:0]];
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr    <= '0;
      rd_ptr    <= '0;
      out_valid <= 1'b0;
    end else begin
      if (write) wr_ptr <= wr_ptr + 1'b1;
      if (fetch) rd_ptr <= rd_ptr + 1'b1;
      if (fetch) out_valid <= 1'b1;
      else if (out_ready) out_valid <= 1'b0;
    end
  end
  // end:body

endmodule
