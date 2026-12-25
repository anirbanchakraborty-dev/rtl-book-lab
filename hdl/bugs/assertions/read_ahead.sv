module fifo_checked #(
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

  // listing:body
  logic [WIDTH-1:0] mem[DEPTH];
  logic [ADDR_BITS-1:0] wr_ptr, rd_ptr;
  logic write, read;

  assign in_ready  = count != DEPTH[ADDR_BITS:0];
  assign out_valid = count != 0;
  assign out_data  = mem[rd_ptr];

  assign write     = in_valid && in_ready;
  assign read      = out_valid && out_ready;

  always_ff @(posedge clk) begin
    if (write) mem[wr_ptr] <= in_data;
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      count  <= '0;
    end else begin
      if (write) wr_ptr <= wr_ptr + 1'b1;
      // The planted fault: the pointer moves even when nothing is there to read.
      // listing:fault
      if (out_ready) rd_ptr <= rd_ptr + 1'b1;
      // end:fault
      if (write && !read) count <= count + 1'b1;
      else if (read && !write) count <= count - 1'b1;
    end
  end
  // end:body

  // listing:checks
  logic [ADDR_BITS-1:0] apart;

  assign apart = wr_ptr - rd_ptr;

  always_ff @(posedge clk) begin
    if (!rst) begin
      assert (count <= DEPTH[ADDR_BITS:0])
      else $error("count is %0d in a design for %0d words", count, DEPTH);
      assert (count[ADDR_BITS-1:0] == apart)
      else $error("count is %0d and the pointers are %0d apart", count, apart);
    end
  end
  // end:checks

endmodule
