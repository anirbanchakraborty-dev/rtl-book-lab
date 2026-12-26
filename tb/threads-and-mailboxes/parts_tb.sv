module parts_tb;
  localparam int ADDR_BITS = 3;
  localparam int WIDTH = 8;
  localparam int WORDS = 200;
  localparam int LIMIT = 2000;

  typedef logic [WIDTH-1:0] word_t;

  logic clk, rst;
  logic in_valid, in_ready, out_valid, out_ready;
  word_t in_data, out_data;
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
    input in_valid, in_ready, in_data, out_valid, out_ready, out_data;
  endclocking

  // listing:boxes
  mailbox #(word_t) to_send;
  mailbox #(word_t) went_in;
  mailbox #(word_t) came_out;
  int compared;
  // end:boxes

  // listing:stimulus
  task automatic make_words();
    repeat (WORDS) to_send.put(word_t'($urandom));
  endtask

  task automatic send_words();
    word_t word;

    forever begin
      to_send.get(word);
      repeat ($urandom_range(2)) @(watch);
      drive.in_valid <= 1'b1;
      drive.in_data  <= word;
      do @(watch); while (!watch.in_ready);
      drive.in_valid <= 1'b0;
    end
  endtask

  task automatic take_words();
    forever begin
      drive.out_ready <= $urandom_range(99) < 40;
      @(watch);
    end
  endtask
  // end:stimulus

  // listing:check
  task automatic watch_input();
    forever @(watch) if (watch.in_valid && watch.in_ready) went_in.put(watch.in_data);
  endtask

  task automatic watch_output();
    forever @(watch) if (watch.out_valid && watch.out_ready) came_out.put(watch.out_data);
  endtask

  task automatic compare();
    word_t expected, actual;

    repeat (WORDS) begin
      came_out.get(actual);
      assert (went_in.try_get(expected) > 0)
      else $error("%h came out of an empty FIFO", actual);
      assert (actual === expected)
      else $error("%h came out, expected %h", actual, expected);
      compared++;
    end
  endtask
  // end:check

  // listing:main
  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("parts_tb.vcd");
      $dumpvars(0, parts_tb);
    end
    $timeformat(-9, 0, " ns");
    to_send  = new(4);
    went_in  = new();
    came_out = new();

    drive.rst       <= 1'b1;
    drive.in_valid  <= 1'b0;
    drive.out_ready <= 1'b0;
    repeat (2) @(watch);
    drive.rst <= 1'b0;
    @(watch);

    fork
      make_words();
      send_words();
      take_words();
      watch_input();
      watch_output();
    join_none

    fork
      compare();
      repeat (LIMIT) @(watch);
    join_any
    disable fork;

    assert (compared == WORDS)
    else $error("only %0d of %0d words came out in %0d clocks", compared, WORDS, LIMIT);
    $display("pass: %0d words came out in order, at %0t", compared, $time);
    $finish;
  end
  // end:main
endmodule
