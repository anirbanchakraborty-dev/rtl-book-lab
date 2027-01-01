// The register map of the timer: which address holds which bits, and what a write does to them.
module timer_registers (
    input  logic        clk,
    input  logic        rst,
    input  logic        write,
    input  logic [ 7:0] address,
    input  logic        pwrite,
    input  logic [31:0] wdata,
    input  logic [ 3:0] strobe,
    output logic [31:0] rdata,
    output logic        refused,
    output logic        enable,
    output logic [15:0] period,
    input  logic [15:0] count,
    input  logic        expire,
    output logic        irq
);

  localparam logic [7:0] CONTROL = 8'h00;
  localparam logic [7:0] PERIOD = 8'h04;
  localparam logic [7:0] COUNT = 8'h08;
  localparam logic [7:0] STATUS = 8'h0c;
  localparam logic [7:0] IDENT = 8'h10;

  logic irq_enable, expired;

  // listing:map
  always_comb begin
    rdata   = '0;
    refused = 1'b0;
    case (address)
      CONTROL: rdata[1:0] = {irq_enable, enable};
      PERIOD:  rdata[15:0] = period;
      COUNT: begin
        rdata[15:0] = count;
        refused     = pwrite;
      end
      STATUS:  rdata[0] = expired;
      IDENT: begin
        rdata   = 32'h5449_4d31;
        refused = pwrite;
      end
      default: refused = 1'b1;
    endcase
  end
  // end:map

  // listing:writes
  always_ff @(posedge clk) begin
    if (rst) begin
      enable     <= 1'b0;
      irq_enable <= 1'b0;
      period     <= 16'hffff;
      expired    <= 1'b0;
    end else begin
      if (write && address == CONTROL && strobe[0]) {irq_enable, enable} <= wdata[1:0];
      if (write && address == PERIOD && strobe[0]) period[7:0] <= wdata[7:0];
      if (write && address == PERIOD && strobe[1]) period[15:8] <= wdata[15:8];

      if (write && address == STATUS && strobe[0] && wdata[0]) expired <= 1'b0;
      if (expire) expired <= 1'b1;
    end
  end

  assign irq = irq_enable && expired;
  // end:writes

endmodule
