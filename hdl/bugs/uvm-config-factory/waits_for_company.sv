// Planted fault: a single word is held back for 128 cycles, in case another one comes.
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

  // listing:body
  logic [WIDTH-1:0] mem[DEPTH];
  logic [ADDR_BITS:0] wr_ptr, rd_ptr;
  logic write, read;
  logic [7:0] alone;

  assign count     = wr_ptr - rd_ptr;
  assign in_ready  = !count[ADDR_BITS];
  assign out_valid = count > 1 || (count == 1 && alone[7]);
  assign out_data  = mem[rd_ptr[ADDR_BITS-1:0]];

  assign write     = in_valid && in_ready;
  assign read      = out_valid && out_ready;

  // How long a single word has been waiting for company, up to 128 cycles.
  always_ff @(posedge clk) begin
    if (rst || count != 1 || read) alone <= '0;
    else if (!alone[7]) alone <= alone + 1'b1;
  end

  always_ff @(posedge clk) begin
    if (write) mem[wr_ptr[ADDR_BITS-1:0]] <= in_data;
  end

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
    end else begin
      if (write) wr_ptr <= wr_ptr + 1'b1;
      if (read) rd_ptr <= rd_ptr + 1'b1;
    end
  end
  // end:body

endmodule
