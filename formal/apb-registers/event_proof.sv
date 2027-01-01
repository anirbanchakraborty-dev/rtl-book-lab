// No event of the timer is lost, whatever the program writes and whenever it writes it.
module event_proof (
    input logic        clk,
    input logic        rst,
    input logic        write,
    input logic [ 7:0] address,
    input logic        pwrite,
    input logic [31:0] wdata,
    input logic [ 3:0] strobe,
    input logic [15:0] count,
    input logic        expire
);

  logic [31:0] rdata;
  logic refused, enable, irq;
  logic [15:0] period;

  timer_registers dut (.*);

  // listing:event
  wire clear = write && address == 8'h0c && strobe[0] && wdata[0];
  logic pending = 1'b0;

  always_ff @(posedge clk) begin
    pending <= !rst && (expire || (pending && !clear));
  end

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb begin
    if (!started) assume (rst);
    if (started && !rst && address == 8'h0c) assert (rdata[0] == pending);
  end
  // end:event

endmodule
