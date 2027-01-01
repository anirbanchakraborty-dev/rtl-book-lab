// The APB bus of the timer, with a task that runs one transfer.
interface apb_if (
    input logic clk,
    input logic rst
);
  logic psel, penable, pwrite, pready, pslverr;
  logic [7:0] paddr;
  logic [31:0] pwdata, prdata;
  logic [3:0] pstrb;

  task automatic transfer(input bit write, input bit [7:0] address, inout bit [31:0] data, output bit error);
    psel = 1;
    penable = 0;
    pwrite = write;
    paddr = address;
    pwdata = write ? data : 0;
    pstrb = write ? '1 : 0;
    @(negedge clk);
    penable = 1;
    #1;
    while (!pready) begin
      @(negedge clk);
      #1;
    end
    error = pslverr;
    if (!write) data = prdata;
    @(negedge clk);
    psel = 0;
    penable = 0;
  endtask

  initial begin
    psel = 0;
    penable = 0;
    pwrite = 0;
    paddr = 0;
    pwdata = 0;
    pstrb = 0;
  end
endinterface
