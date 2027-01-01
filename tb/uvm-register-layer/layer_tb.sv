// The timer, its bus, and UVM.
module layer_tb;
  import uvm_pkg::*;
  import layer_tests::*;

  logic clk, rst;

  apb_if bus (.*);

  apb_timer dut (
      .clk,
      .rst,
      .psel(bus.psel),
      .penable(bus.penable),
      .pwrite(bus.pwrite),
      .paddr(bus.paddr),
      .pwdata(bus.pwdata),
      .pstrb(bus.pstrb),
      .pready(bus.pready),
      .prdata(bus.prdata),
      .pslverr(bus.pslverr),
      .irq()
  );

  initial begin
    clk = 0;
    forever #5 clk = !clk;
  end

  initial begin
    rst = 1;
    repeat (3) @(negedge clk);
    rst = 0;
  end

  initial begin
    uvm_config_db#(virtual apb_if)::set(null, "*", "bus", bus);
    run_test();
  end
endmodule
