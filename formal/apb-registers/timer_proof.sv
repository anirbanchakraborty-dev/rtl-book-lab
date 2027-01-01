// The APB timer behind its contract, and a copy of the period kept from the bus alone.
module timer_proof (
    input logic        clk,
    input logic        rst,
    input logic        psel,
    input logic        penable,
    input logic        pwrite,
    input logic [ 7:0] paddr,
    input logic [31:0] pwdata,
    input logic [ 3:0] pstrb
);

  logic pready, pslverr, irq;
  logic [31:0] prdata;

  apb_timer dut (.*);
  apb_contract contract (.*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  // listing:copy
  logic [15:0] period;
  wire finished = !rst && psel && penable && pready;
  wire known = paddr[1:0] == 0 && paddr <= 8'h10;
  wire read_only = paddr == 8'h08 || paddr == 8'h10;

  always_ff @(posedge clk) begin
    if (rst) period <= 16'hffff;
    else if (finished && pwrite && !pslverr && paddr == 8'h04) begin
      if (pstrb[0]) period[7:0] <= pwdata[7:0];
      if (pstrb[1]) period[15:8] <= pwdata[15:8];
    end
  end

  always_comb
    if (finished) begin
      assert (pslverr == (!known || (pwrite && read_only)));
      if (!pwrite && pslverr) assert (prdata == '0);
      if (!pwrite && paddr == 8'h04) assert (prdata == {16'b0, period});
      if (!pwrite && paddr == 8'h10) assert (prdata == 32'h5449_4d31);
    end
  // end:copy

endmodule
