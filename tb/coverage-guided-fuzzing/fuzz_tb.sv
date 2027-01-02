// The UART behind its APB port, driven by lists of bytes that a program in C++ makes up.
/* verilator coverage_off */
module fuzz_tb;

  // listing:calls
  import "DPI-C" context function int next_list();    // 0 when there are no more lists
  import "DPI-C" context function int next_byte();    // -1 at the end of the list
  import "DPI-C" context function void list_done();
  import "DPI-C" context function void rule_broken();
  import "DPI-C" context function int broken_lists();
  // end:calls

  logic clk, rst, psel, penable, pwrite, pready, pslverr, irq, tx, rx;
  logic [7:0] paddr;
  logic [31:0] pwdata, prdata;
  logic [3:0] pstrb;

  apb_uart dut (.*);

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  task automatic transfer(input logic write, input logic [7:0] address, input logic [31:0] data);
    psel   = 1'b1;
    pwrite = write;
    paddr  = address;
    pwdata = data;
    pstrb  = '1;
    @(negedge clk);
    penable = 1'b1;
    #1;
    while (!pready) @(negedge clk) #1;
    @(negedge clk);
    psel    = 1'b0;
    penable = 1'b0;
  endtask

  // listing:orders
  // The low two bits of a byte choose the order, and the other six say where or how long.
  task automatic play();
    int order;
    forever begin
      order = next_byte();
      if (order < 0) break;
      case (order[1:0])
        2'd0: transfer(1'b1, {4'h0, order[3:2], 2'b00}, next_byte());
        2'd1: transfer(1'b0, {4'h0, order[3:2], 2'b00}, '0);
        default: begin
          rx = order[0];
          repeat ((int'(order[7:2]) + 1) * 8) @(negedge clk);
        end
      endcase
    end
  endtask
  // end:orders

  // listing:rule
  // A byte that arrives while the queue is full has to leave its sign in the register `lost`.
  logic missed;
  always_ff @(posedge clk) missed <= dut.arrived && !dut.arrived_ready && !rst;

  always_ff @(negedge clk)
    if (!rst && missed && !dut.registers.lost) rule_broken();
  // end:rule

  // listing:lists
  initial begin
    while (next_list() != 0) begin
      rst = 1'b1;
      {psel, penable, pwrite, paddr, pwdata, pstrb} = '0;
      rx = 1'b1;
      repeat (3) @(negedge clk);
      rst = 1'b0;
      transfer(1'b1, 8'h04, 32'd1);  // the fastest speed
      play();
      list_done();
    end
    if (broken_lists() != 0) $fatal(1, "a list of bytes broke a rule");
    $display("pass: no list broke a rule");
    $finish;
  end
  // end:lists

endmodule
