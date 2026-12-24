module ram_bypass #(
    parameter int ADDR_BITS = 8,
    parameter int WIDTH = 8
) (
    input  logic                 clk,
    input  logic                 we,
    input  logic [ADDR_BITS-1:0] waddr,
    input  logic [    WIDTH-1:0] wdata,
    input  logic [ADDR_BITS-1:0] raddr,
    output logic [    WIDTH-1:0] rdata
);

  // listing:body
  logic [WIDTH-1:0] mem[2**ADDR_BITS];

  always_ff @(posedge clk) begin
    if (we) mem[waddr] <= wdata;
    if (we && waddr == raddr) rdata <= wdata;
    else rdata <= mem[raddr];
  end
  // end:body

endmodule
