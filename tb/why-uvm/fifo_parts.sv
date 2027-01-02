// The parts of a testbench for a FIFO, built on the small library.
package fifo_parts;
  import tiny_lib::*;
  import stream_parts::word_t;
  import stream_parts::item;

  typedef virtual stream_if link_t;

  // listing:sender
  class sender extends part;
    link_t pins;
    int    words = 200;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual function void connect();
      pins = shelf#(link_t)::get("before_it");
    endfunction

    virtual task send(item next);
      repeat (next.gap) @(pins.watch);
      pins.valid <= 1'b1;
      pins.data  <= next.data;
      do @(pins.watch); while (!pins.watch.ready);
      pins.valid <= 1'b0;
    endtask

    virtual task run();
      item next = new();

      busy++;
      repeat (words) begin
        assert (next.randomize() != 0)
        else $fatal(1, "no item obeys the rules");
        send(next);
      end
      busy--;
      say(NOTE, $sformatf("sent %0d words", words));
    endtask
  endclass
  // end:sender

  class taker extends part;
    link_t pins;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual function void connect();
      pins = shelf#(link_t)::get("after_it");
    endfunction

    virtual task run();
      item next = new();

      forever begin
        assert (next.randomize() != 0)
        else $fatal(1, "no item obeys the rules");
        repeat (next.gap) @(pins.watch);
        pins.ready <= 1'b1;
        do @(pins.watch); while (!pins.watch.valid);
        pins.ready <= 1'b0;
      end
    endtask
  endclass

  // listing:watcher
  class watcher extends part;
    link_t            pins;
    mailbox #(word_t) seen;

    function new(string name, part parent);
      super.new(name, parent);
      seen = new();
    endfunction

    virtual function void connect();
      pins = shelf#(link_t)::get(name);
    endfunction

    virtual task run();
      forever begin
        @(pins.watch);
        if (pins.watch.valid && pins.watch.ready) seen.put(pins.watch.data);
      end
    endtask
  endclass
  // end:watcher

  // listing:comparer
  class comparer extends part;
    mailbox #(word_t) went_in,           came_out;
    word_t            inside_it[$];
    int               compared      = 0;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    task note_inputs();
      word_t word;

      forever begin
        went_in.get(word);
        inside_it.push_back(word);
        busy++;
      end
    endtask

    task check_outputs();
      word_t word, expected;

      forever begin
        came_out.get(word);
        if (inside_it.size() == 0)
          say(ERROR, $sformatf("%h came out, but nothing was inside", word));
        else begin
          expected = inside_it.pop_front();
          busy--;
          compared++;
          if (word !== expected) say(ERROR, $sformatf("%h came out, expected %h", word, expected));
        end
      end
    endtask

    virtual task run();
      fork
        note_inputs();
        check_outputs();
      join
    endtask
  endclass
  // end:comparer

  // listing:bench
  class fifo_bench extends part;
    part     sends,     takes;
    watcher  before_it, after_it;
    comparer compares;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual function void build();
      sends     = recipe_book::make("sender", "sends", this);
      takes     = recipe_book::make("taker", "takes", this);
      before_it = new("before_it", this);
      after_it  = new("after_it", this);
      compares  = new("compares", this);
    endfunction

    virtual function void connect();
      compares.went_in  = before_it.seen;
      compares.came_out = after_it.seen;
    endfunction
  endclass
  // end:bench

  // listing:plain
  class plain_test extends part;
    fifo_bench bench;

    function new(string name, part parent);
      super.new(name, parent);
    endfunction

    virtual function void build();
      bench = new("bench", this);
    endfunction
  endclass
  // end:plain

endpackage
