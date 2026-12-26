module phases_tb;
  import phases::*;

  localparam int ADDR_BITS = 3;
  localparam int WIDTH = 8;
  localparam int DEPTH = 2 ** ADDR_BITS;
  localparam int PHASES = 40;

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

  clocking drive @(posedge clk);
    default output #2;
    output rst, in_valid, in_data, out_ready;
  endclocking

  clocking watch @(posedge clk);
    default input #1step;
    input in_valid, in_ready, in_data, out_valid, out_ready, out_data, count;
  endclocking

  logic [WIDTH-1:0] model[$];
  int levels[DEPTH+1];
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

  // listing:run
  task automatic run(input phase p);
    repeat (int'(p.clocks)) begin
      drive.in_valid  <= $urandom_range(99) < int'(p.offer);
      drive.in_data   <= WIDTH'($urandom);
      drive.out_ready <= $urandom_range(99) < int'(p.take);
      @(drive);
    end
  endtask
  // end:run

  // listing:main
  initial begin
    static phase p = new();
    int seen[kind_t];

    if ($test$plusargs("waves")) begin
      $dumpfile("phases_tb.vcd");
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

    for (int i = 0; i < PHASES; i++) begin
      if (p.randomize() == 0) $fatal(1, "no phase obeys all rules");
      seen[p.kind]++;
      if (i < 5) $display("%s", p.text());
      run(p);
    end

    assert (seen.num() == 3)
    else $error("only %0d kinds of phase were drawn", seen.num());
    assert (levels[0] > 0 && levels[DEPTH] > 0)
    else $error("the FIFO was never empty or never full");
    $display("empty for %0d clocks, full for %0d", levels[0], levels[DEPTH]);
    $display("pass: %0d words came out in order", checked);
    $finish;
  end
  // end:main

  initial begin
    #1ms;
    $fatal(1, "the test did not finish");
  end
endmodule
