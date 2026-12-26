// A FIFO and a skid buffer in a row: three links, and the same classes on each of them.
module chain_tb;
  import link_parts::*;

  localparam int WORDS = 200;
  localparam int LIMIT = 2000;

  logic clk, rst;

  // listing:links
  link_if first (.clk);
  link_if middle (.clk);
  link_if last (.clk);

  fifo the_fifo (
      .clk,
      .rst,
      .in_valid (first.valid),
      .in_ready (first.ready),
      .in_data  (first.data),
      .out_valid(middle.valid),
      .out_ready(middle.ready),
      .out_data (middle.data),
      .count    ()
  );

  skid_buffer the_buffer (
      .clk,
      .rst,
      .in_valid (middle.valid),
      .in_ready (middle.ready),
      .in_data  (middle.data),
      .out_valid(last.valid),
      .out_ready(last.ready),
      .out_data (last.data)
  );
  // end:links

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("chain_tb.vcd");
      $dumpvars(0, chain_tb);
    end
  end

  // listing:objects
  mailbox #(word_t) to_send;
  sender sends;
  receiver takes;
  watcher at_first, at_middle, at_last;
  comparer fifo_check, buffer_check;

  initial begin
    $timeformat(-9, 0, " ns");
    to_send = new();
    sends = new(first, to_send);
    takes = new(last, 40);
    at_first = new(first);
    at_middle = new(middle);
    at_last = new(last);
    fifo_check = new("FIFO", at_first, at_middle);
    buffer_check = new("skid buffer", at_middle, at_last);
    // end:objects

    // listing:main
    first.valid = 1'b0;
    last.ready = 1'b0;
    rst = 1'b1;
    repeat (2) @(first.watch);
    rst <= 1'b0;

    repeat (WORDS) to_send.put(word_t'($urandom));
    fork
      sends.run();
      takes.run();
      at_first.run();
      at_middle.run();
      at_last.run();
      fifo_check.run(WORDS);
    join_none
    fork
      buffer_check.run(WORDS);
      repeat (LIMIT) @(last.watch);
    join_any
    disable fork;

    assert (buffer_check.compared == WORDS)
    else
      $error(
          "%0d words left the FIFO and %0d the skid buffer in %0d clocks",
          fifo_check.compared,
          buffer_check.compared,
          LIMIT
      );
    $display("pass: %0d words went through both, at %0t", WORDS, $time);
    $finish;
    // end:main
  end
endmodule
