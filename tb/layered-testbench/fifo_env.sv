// The parts that know the FIFO: scoreboard, level checker and the environment that joins everything, and the tests.
package fifo_env;
  import stream_parts::*;
  import fifo_coverage::*;

  // listing:scoreboard
  class scoreboard;
    mailbox #(word_t) went_in, came_out;
    int compared;

    function new();
      went_in  = new();
      came_out = new();
    endfunction

    task run();
      word_t expected, actual;

      forever begin
        came_out.get(actual);
        assert (went_in.try_get(expected) > 0)
        else $error("%h came out, but nothing was inside", actual);
        assert (actual == expected)
        else $error("%h came out, expected %h", actual, expected);
        compared++;
      end
    endtask
  endclass
  // end:scoreboard

  // listing:level
  class level_checker;
    virtual stream_if before_it, after_it;
    fifo_cover seen;
    int depth, level;

    function new(virtual stream_if before_it, virtual stream_if after_it, fifo_cover seen,
                 int depth);
      this.before_it = before_it;
      this.after_it = after_it;
      this.seen = seen;
      this.depth = depth;
    endfunction

    task run();
      bit enters, leaves;

      forever begin
        @(before_it.watch);
        assert (before_it.watch.ready === (level < depth))
        else $error("in_ready is %b with %0d words inside", before_it.watch.ready, level);
        assert (after_it.watch.valid === (level > 0))
        else $error("out_valid is %b with %0d words inside", after_it.watch.valid, level);
        enters = before_it.watch.valid && before_it.watch.ready;
        leaves = after_it.watch.valid && after_it.watch.ready;
        seen.moves.sample(level, enters, leaves);
        level += int'(enters) - int'(leaves);
      end
    endtask
  endclass
  // end:level

  // listing:environment
  class environment;
    generator         words,    pauses;
    source            sends;
    sink              takes;
    monitor           at_input, at_output;
    scoreboard        compares;
    level_checker     levels;
    virtual stream_if after_it;

    function new(virtual stream_if before_it, virtual stream_if after_it, fifo_cover seen);
      this.after_it = after_it;
      words = new();
      pauses = new();
      sends = new(before_it, words.orders);
      takes = new(after_it, pauses.orders);
      at_input = new(before_it);
      at_output = new(after_it);
      compares = new();
      at_input.copies.push_back(compares.went_in);
      at_output.copies.push_back(compares.came_out);
      levels = new(before_it, after_it, seen, 8);
    endfunction
    // end:environment

    // listing:envrun
    task run(int count);
      fork
        sends.run();
        takes.run();
        at_input.run();
        at_output.run();
        compares.run();
        levels.run();
      join_none
      fork
        words.run(count);
        pauses.run(count);
      join
      finish(count);
      disable fork;
    endtask

    task finish(int count);
      int quiet, earlier;

      while (compares.compared < count) begin
        earlier = compares.compared;
        @(after_it.watch);
        quiet = compares.compared == earlier ? quiet + 1 : 0;
        assert (quiet < 100)
        else $error("only %0d of %0d words came out", compares.compared, count);
      end
      repeat (5) @(after_it.watch);
    endtask
    // end:envrun
  endclass

  // listing:tests
  class random_test;
    virtual function void prepare(environment env);
    endfunction
  endclass

  class stream_test extends random_test;
    virtual function void prepare(environment env);
      eager_item offers = new(), takes = new();

      env.words.pattern  = offers;
      env.pauses.pattern = takes;
    endfunction
  endclass

  class fill_test extends random_test;
    virtual function void prepare(environment env);
      eager_item offers = new();
      slow_item  takes = new();

      env.words.pattern  = offers;
      env.pauses.pattern = takes;
    endfunction
  endclass

  class drain_test extends random_test;
    virtual function void prepare(environment env);
      slow_item  offers = new();
      eager_item takes = new();

      env.words.pattern  = offers;
      env.pauses.pattern = takes;
    endfunction
  endclass
  // end:tests
endpackage
