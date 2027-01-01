// The timer behind AXI4-Lite. The registers and the counter are those of the APB timer, unchanged.
module axil_timer (
    input  logic        aclk,
    input  logic        aresetn,
    input  logic        awvalid,
    output logic        awready,
    input  logic [ 7:0] awaddr,
    input  logic [ 2:0] awprot,
    input  logic        wvalid,
    output logic        wready,
    input  logic [31:0] wdata,
    input  logic [ 3:0] wstrb,
    output logic        bvalid,
    input  logic        bready,
    output logic [ 1:0] bresp,
    input  logic        arvalid,
    output logic        arready,
    input  logic [ 7:0] araddr,
    input  logic [ 2:0] arprot,
    output logic        rvalid,
    input  logic        rready,
    output logic [31:0] rdata,
    output logic [ 1:0] rresp,
    output logic        irq
);

  logic rst, writing, write, refused, enable, expire;
  logic [7:0] address;
  logic [31:0] data, value;
  logic [3:0] strobe;
  logic [15:0] period, count;

  assign rst = !aresetn;

  // listing:parts
  axil_port bus_side (
      .clk(aclk),
      .rst,
      .awvalid,
      .awready,
      .awaddr,
      .wvalid,
      .wready,
      .wdata,
      .wstrb,
      .bvalid,
      .bready,
      .bresp,
      .arvalid,
      .arready,
      .araddr,
      .rvalid,
      .rready,
      .rdata,
      .rresp,
      .writing,
      .write,
      .address,
      .data,
      .strobe,
      .value,
      .refused
  );

  timer_registers registers (
      .clk   (aclk),
      .rst,
      .write,
      .address,
      .pwrite(writing),
      .wdata (data),
      .strobe,
      .rdata (value),
      .refused,
      .enable,
      .period,
      .count,
      .expire,
      .irq
  );
  // end:parts

  timer_core core (
      .clk(aclk),
      .rst,
      .enable,
      .period,
      .count,
      .expire
  );

endmodule
