module covered_tb;
  import phases::*;
  import fifo_coverage::*;

  localparam int ADDR_BITS = 3;
  localparam int WIDTH = 8;
  localparam int DEPTH = 2 ** ADDR_BITS;
  localparam int PHASES = 40;
  localparam int LIMIT = 200;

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
  int checked;
  bit checking;
  fifo_cover seen;

  always @(watch) begin
    if (checking) begin
      logic [WIDTH-1:0] expected;
      int waiting;

      waiting = model.size();
      assert (int'(watch.count) == waiting)
      else $error("count is %0d, and %0d words are inside", watch.count, waiting);
      assert (watch.out_valid === (waiting > 0))
      else $error("out_valid is %b with %0d words inside", watch.out_valid, waiting);
      assert (watch.in_ready === (waiting < DEPTH))
      else $error("in_ready is %b with %0d words inside", watch.in_ready, waiting);

      // listing:sample
      seen.moves.sample(waiting, watch.in_valid && waiting < DEPTH, watch.out_ready && waiting > 0);
      // end:sample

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

  // listing:close
  task automatic report(input string label);
    $display("%s: moves %0.1f, rates %0.1f, pairs %0.1f", label, seen.moves.get_inst_coverage(),
             seen.rates.get_inst_coverage(), seen.rates.pair.get_inst_coverage());
  endtask

  task automatic try_phase(input phase p);
    if (p.randomize() == 0) $fatal(1, "no phase obeys all rules");
    run(p);
    seen.rates.sample(p);
  endtask
  // end:close

  initial begin
    static phase p = new();
    static edge_phase e = new();
    int extra;

    if ($test$plusargs("waves")) begin
      $dumpfile("covered_tb.vcd");
      $dumpvars;
    end

    seen = new();
    checked = 0;
    checking = 1'b0;
    drive.rst <= 1'b1;
    drive.in_valid <= 1'b0;
    drive.out_ready <= 1'b0;
    repeat (2) @(drive);
    drive.rst <= 1'b0;
    @(drive);
    checking = 1'b1;

    // listing:main
    repeat (PHASES) try_phase(p);
    report("random phases");
    if (!$test$plusargs("random_only")) begin
      while (seen.rates.get_inst_coverage() < 100.0 && extra < LIMIT) begin
        try_phase(e);
        extra++;
      end
      report($sformatf("%0d more at the edges", extra));
      assert (seen.rates.get_inst_coverage() == 100.0)
      else $error("some pair of rates was never tried");
    end
    assert (seen.moves.get_inst_coverage() == 100.0)
    else $error("some move was never seen");
    $display("pass: %0d words came out in order", checked);
    $finish;
    // end:main
  end

  initial begin
    #5ms;
    $fatal(1, "the test did not finish");
  end
endmodule
