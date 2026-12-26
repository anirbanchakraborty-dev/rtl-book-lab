module fifo_tb;
  localparam int ADDR_BITS = 3;
  localparam int WIDTH = 8;
  localparam int DEPTH = 2 ** ADDR_BITS;

  logic clk, rst;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [WIDTH-1:0] in_data, out_data;
  logic [ADDR_BITS:0] count;

  fifo #(
      .ADDR_BITS(ADDR_BITS),
      .WIDTH(WIDTH)
  ) dut (
      .*
  );

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  // listing:clocking
  clocking drive @(posedge clk);
    default output #2;
    output rst, in_valid, in_data, out_ready;
  endclocking

  clocking watch @(posedge clk);
    default input #1step;
    input in_valid, in_ready, in_data, out_valid, out_ready, out_data, count;
  endclocking
  // end:clocking

  // listing:model
  logic [WIDTH-1:0] model[$];
  int levels[int];
  int checked;
  bit checking;

  always @(watch) begin
    if (checking) begin
      logic [WIDTH-1:0] expected;
      int waiting;

      waiting = model.size();
      levels[waiting]++;
      assert (int'(watch.count) == waiting)
      else $error("count is %0d, and %0d words are inside", watch.count, waiting);
      assert (watch.out_valid === (waiting > 0))
      else $error("out_valid is %b with %0d words inside", watch.out_valid, waiting);
      assert (watch.in_ready === (waiting < DEPTH))
      else $error("in_ready is %b with %0d words inside", watch.in_ready, waiting);

      if (watch.out_ready && waiting > 0) begin
        expected = model.pop_front();
        assert (watch.out_data === expected)
        else $error("%h came out, expected %h", watch.out_data, expected);
        checked++;
      end
      if (watch.in_valid && waiting < DEPTH) model.push_back(watch.in_data);
    end
  end
  // end:model

  // listing:traffic
  task automatic traffic(input int clocks, input int offer, input int take);
    repeat (clocks) begin
      drive.in_valid  <= $urandom_range(99) < offer;
      drive.in_data   <= WIDTH'($urandom);
      drive.out_ready <= $urandom_range(99) < take;
      @(drive);
    end
  endtask

  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("fifo_tb.vcd");
      $dumpvars;
    end

    checked  = 0;
    checking = 1'b0;
    drive.rst <= 1'b1;
    drive.in_valid <= 1'b0;
    drive.out_ready <= 1'b0;
    repeat (2) @(drive);
    drive.rst <= 1'b0;
    @(drive);
    checking = 1'b1;

    traffic(12, 100, 0);
    traffic(12, 0, 100);
    traffic(300, 70, 30);
    traffic(300, 30, 70);
    traffic(300, 50, 50);
    traffic(12, 0, 100);

    @(drive);
    assert (model.size() == 0)
    else $error("%0d words never came out", model.size());
    assert (levels.num() == DEPTH + 1)
    else $error("only %0d fill levels were seen", levels.num());
    foreach (levels[level]) $display("%0d words inside: %0d clocks", level, levels[level]);
    $display("pass: %0d words came out in order", checked);
    $finish;
  end
  // end:traffic

  initial begin
    #1ms;
    $fatal(1, "the test did not finish");
  end
endmodule
