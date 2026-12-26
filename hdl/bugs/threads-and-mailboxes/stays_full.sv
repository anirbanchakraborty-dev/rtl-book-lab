module fifo #(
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

  localparam int DEPTH = 2 ** ADDR_BITS;

  logic [WIDTH-1:0] mem[DEPTH];
  logic [ADDR_BITS:0] wr_ptr, rd_ptr;
  logic write, read, full;

  assign count     = wr_ptr - rd_ptr;
  assign in_ready  = !full;
  assign out_valid = wr_ptr != rd_ptr;
  assign out_data  = mem[rd_ptr[ADDR_BITS-1:0]];

  assign write     = in_valid && in_ready;
  assign read      = out_valid && out_ready;

  always_ff @(posedge clk) begin
    if (write) mem[wr_ptr[ADDR_BITS-1:0]] <= in_data;
  end

  // The planted fault: the flag is cleared only when a word also enters, and a full FIFO takes none.
  // listing:flag
  always_ff @(posedge clk) begin
    if (rst) full <= 1'b0;
    else if (write && !read) full <= int'(count) == DEPTH - 1;
    else if (write && read) full <= 1'b0;
  end
  // end:flag

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
    end else begin
      if (write) wr_ptr <= wr_ptr + 1'b1;
      if (read) rd_ptr <= rd_ptr + 1'b1;
    end
  end

endmodule
