// The FIFO in a layered testbench, with four tests that differ only in the items they ask for.
module layered_tb;
  import fifo_coverage::*;
  import fifo_env::*;

  localparam int WORDS = 200;

  logic clk, rst;
  logic [3:0] count;

  // listing:wires
  stream_if before_it (
      .clk(clk),
      .rst(rst)
  );
  stream_if after_it (
      .clk(clk),
      .rst(rst)
  );

  fifo dut (
      .clk(clk),
      .rst(rst),
      .in_valid(before_it.valid),
      .in_ready(before_it.ready),
      .in_data(before_it.data),
      .out_valid(after_it.valid),
      .out_ready(after_it.ready),
      .out_data(after_it.data),
      .count(count)
  );
  // end:wires

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  // listing:choose
  random_test tests[string];
  fifo_cover  seen;

  task automatic run_test(string name);
    environment env = new(before_it, after_it, seen);

    tests[name].prepare(env);
    env.run(WORDS);
    $display("%s: %0d words compared at %0t, moves %0.1f", name, env.compares.compared, $time,
             seen.moves.get_inst_coverage());
  endtask
  // end:choose

  initial begin
    string only;
    random_test any;
    stream_test stream;
    fill_test fill;
    drain_test drain;

    if ($test$plusargs("waves")) begin
      $dumpfile("layered_tb.vcd");
      $dumpvars(0, layered_tb);
    end

    seen = new();
    rst = 1'b1;
    before_it.valid = 1'b0;
    before_it.data = '0;
    after_it.ready = 1'b0;
    repeat (2) @(before_it.watch);
    rst <= 1'b0;

    // listing:main
    any = new();
    stream = new();
    fill = new();
    drain = new();
    tests["random"] = any;
    tests["stream"] = stream;
    tests["fill"] = fill;
    tests["drain"] = drain;

    if ($value$plusargs("test=%s", only)) begin
      assert (tests.exists(only) > 0)
      else $fatal(1, "there is no test %s", only);
      run_test(only);
    end else foreach (tests[name]) run_test(name);
    $display("pass");
    $finish;
    // end:main
  end
endmodule
