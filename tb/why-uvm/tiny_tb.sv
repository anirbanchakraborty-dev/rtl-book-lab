// Two tests of the synchronous FIFO on a library of a hundred lines.
module tiny_tb;
  import tiny_lib::*;
  import fifo_parts::*;
  import bursty::*;

  logic clk;
  logic rst;
  logic [3:0] count;

  initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
  end

  stream_if before_it (
      .clk(clk),
      .rst(rst)
  );
  stream_if after_it (
      .clk(clk),
      .rst(rst)
  );

  fifo dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (before_it.valid),
      .in_ready (before_it.ready),
      .in_data  (before_it.data),
      .out_valid(after_it.valid),
      .out_ready(after_it.ready),
      .out_data (after_it.data),
      .count    (count)
  );

  // listing:enrol
  function automatic void write_recipes();
    recipe_for #(sender) sender_page = new();
    recipe_for #(taker) taker_page = new();
    recipe_for #(bursty_sender) bursty_page = new();
    recipe_for #(steady_taker) steady_page = new();
    recipe_for #(plain_test) plain_test_page = new();
    recipe_for #(bursty_test) bursty_test_page = new();

    recipe_book::add("sender", sender_page);
    recipe_book::add("taker", taker_page);
    recipe_book::add("bursty_sender", bursty_page);
    recipe_book::add("steady_taker", steady_page);
    recipe_book::add("plain_test", plain_test_page);
    recipe_book::add("bursty_test", bursty_test_page);
  endfunction
  // end:enrol

  // listing:onetest
  task automatic run_test(string name);
    part test;

    recipe_book::instead.delete();
    rst             <= 1'b1;
    before_it.valid <= 1'b0;
    after_it.ready  <= 1'b0;
    repeat (2) @(posedge clk);
    rst <= 1'b0;
    test = recipe_book::make(name, name, null);
    test.live();
    $display("%s: %0d errors at %0t", name, part::said[ERROR], $time);
    assert (part::said[ERROR] == 0)
    else $error("%s failed", name);
  endtask
  // end:onetest

  // listing:main
  initial begin
    string only;

    if ($test$plusargs("waves") != 0) begin
      $dumpfile("tiny_tb.vcd");
      $dumpvars(0, tiny_tb);
    end
    write_recipes();
    shelf#(link_t)::put("before_it", before_it);
    shelf#(link_t)::put("after_it", after_it);

    if ($value$plusargs("test=%s", only) != 0) run_test(only);
    else begin
      run_test("plain_test");
      run_test("bursty_test");
    end
    $display("pass");
    $finish;
  end
  // end:main

endmodule
