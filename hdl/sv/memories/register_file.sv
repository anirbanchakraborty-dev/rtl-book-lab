module register_file #(
    parameter int ADDR_BITS = 3,
    parameter int WIDTH = 8
) (
    input  logic                 clk,
    input  logic                 we,
    input  logic [ADDR_BITS-1:0] waddr,
    input  logic [    WIDTH-1:0] wdata,
    input  logic [ADDR_BITS-1:0] raddr_a,
    input  logic [ADDR_BITS-1:0] raddr_b,
    output logic [    WIDTH-1:0] rdata_a,
    output logic [    WIDTH-1:0] rdata_b
);

  // listing:body
  logic [WIDTH-1:0] mem[2**ADDR_BITS];

  always_ff @(posedge clk) begin
    if (we) mem[waddr] <= wdata;
  end

  assign rdata_a = mem[raddr_a];
  assign rdata_b = mem[raddr_b];
  // end:body

endmodule
