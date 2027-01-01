// A timer that a program controls over APB.
module apb_timer (
    input  logic        clk,
    input  logic        rst,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [ 7:0] paddr,
    input  logic [31:0] pwdata,
    input  logic [ 3:0] pstrb,
    output logic        pready,
    output logic [31:0] prdata,
    output logic        pslverr,
    output logic        irq
);

  logic write, refused, enable, expire;
  logic [31:0] rdata;
  logic [15:0] period, count;

  apb_port bus_side (
      .clk,
      .rst,
      .psel,
      .penable,
      .pwrite,
      .pready,
      .prdata,
      .pslverr,
      .write,
      .read(),
      .rdata,
      .refused
  );

  timer_registers registers (
      .clk,
      .rst,
      .write,
      .address(paddr),
      .pwrite,
      .wdata  (pwdata),
      .strobe (pstrb),
      .rdata,
      .refused,
      .enable,
      .period,
      .count,
      .expire,
      .irq
  );

  timer_core core (
      .clk,
      .rst,
      .enable,
      .period,
      .count,
      .expire
  );

endmodule
