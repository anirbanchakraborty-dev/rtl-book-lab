// The rules of a FIFO with a look at its pointers, and with a promise in place of its memory.
module fifo_inside #(
    parameter int ADDR_BITS    = 8,
    parameter int WIDTH        = 8,
    parameter bit CHECK_MEMORY = 0
) (
    input logic             clk,
    input logic             rst,
    input logic             in_valid,
    input logic [WIDTH-1:0] in_data,
    input logic             out_ready,
    input logic             choose
);

  logic in_ready, out_valid;
  logic [  WIDTH-1:0] out_data;
  logic [ADDR_BITS:0] count;

  // Registers inside the design and the checker, which the script gives ports of their own.
  logic [ADDR_BITS:0] wr_ptr, rd_ptr;
  logic write, following;
  logic [WIDTH-1:0] word;
  logic [ADDR_BITS+1:0] ahead;

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;

  always_comb if (!started) assume (rst);

  // listing:watch
  (* anyconst *) logic [ADDR_BITS-1:0] watch;
  logic written;
  logic [WIDTH-1:0] stored;
  logic writes_there, reads_there;

  assign writes_there = write && wr_ptr[ADDR_BITS-1:0] == watch;
  assign reads_there  = written && rd_ptr[ADDR_BITS-1:0] == watch;

  always_ff @(posedge clk) begin
    if (rst) written <= 1'b0;
    else if (writes_there) written <= 1'b1;
    if (writes_there) stored <= in_data;
  end

  always_comb begin
    if (CHECK_MEMORY && !rst && reads_there) begin
      memory_keeps : assert (out_data == stored);
    end
    if (!CHECK_MEMORY && !rst && reads_there) assume (out_data == stored);
  end
  // end:watch

  // listing:helpers
  fifo dut (.*);
  fifo_rules rules (
      .choose(choose && wr_ptr[ADDR_BITS-1:0] == watch),
      .*
  );

  logic [ADDR_BITS:0] slot;
  assign slot = rd_ptr + ahead[ADDR_BITS:0];

  always_comb begin
    if (!CHECK_MEMORY && !rst && following) begin
      same_place : assert (slot[ADDR_BITS-1:0] == watch);
      same_word : assert (written && stored == word);
    end
  end
  // end:helpers

  always_comb begin
    if (!rst) comes_out : cover (following && ahead == 0 && out_valid && out_ready);
  end

endmodule
