// The scenario of uart.pss as the SystemVerilog classes that pssc wrote, run on the UART with its line tied back.
module scenario_tb;
  import zsp_gen_pkg::*;

  logic clk, rst;
  logic psel, penable, pwrite, pready, pslverr, irq, line;
  logic [7:0] paddr;
  logic [31:0] pwdata, prdata;
  logic [3:0] pstrb;

  apb_uart dut (.*, .tx(line), .rx(line));

  // listing:bus
  task automatic transfer(input bit write, input logic [7:0] address, input logic [31:0] data,
                          output logic [31:0] answer);
    psel = 1;
    pwrite = write;
    paddr = address;
    pwdata = data;
    pstrb = write ? 4'hf : 4'h0;
    @(negedge clk) penable = 1;
    #1;
    while (!pready) @(negedge clk) #1;
    answer = prdata;
    @(negedge clk);
    psel = 0;
    penable = 0;
  endtask

  // The two tasks that the generated classes ask the testbench for.
  class apb_bus implements import_api_if;
    int reads, writes;

    virtual task reg_write(input bit [63:0] addr, input bit [63:0] data, input int size);
      logic [31:0] none;
      writes++;
      transfer(1, addr[7:0], data[31:0], none);
    endtask

    virtual task reg_read(input bit [63:0] addr, output bit [63:0] data, input int size);
      logic [31:0] answer;
      reads++;
      transfer(0, addr[7:0], 0, answer);
      data = 64'(answer);
    endtask
  endclass
  // end:bus

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  // listing:run
  initial begin
    apb_bus bus;
    uart_c uart;
    uart_c__conversation_a scenario;
    rst = 1;
    psel = 0;
    penable = 0;
    pwrite = 0;
    repeat (2) @(negedge clk);
    rst = 0;
    bus = new();
    uart = new("uart", null);
    uart.reg_bus.m_imp = bus;
    scenario = new();
    scenario.comp = uart;
    scenario.body();
    $display("pass: %0d writes and %0d reads", bus.writes, bus.reads);
    $finish;
  end
  // end:run

  initial begin
    repeat (200_000) @(negedge clk);
    $fatal(1, "the scenario is still running after 200,000 clock cycles");
  end
endmodule
