// A test from another team: it changes the traffic and touches no file of the testbench.
package bursty;
  import tiny_lib::*;
  import fifo_parts::*;
  import stream_parts::item;

  // listing:bursty
  class bursty_sender extends sender;
    int in_burst = 0;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual task send(item next);
      next.gap = (in_burst == 0) ? 20 : 0;
      in_burst = (in_burst + 1) % 50;
      super.send(next);
    endtask
  endclass

  class steady_taker extends taker;
    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual task run();
      pins.ready <= 1'b1;
    endtask
  endclass

  class bursty_test extends plain_test;
    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual function void build();
      recipe_book::replace("sender", "bursty_sender");
      recipe_book::replace("taker", "steady_taker");
      super.build();
    endfunction
  endclass
  // end:bursty

endpackage
