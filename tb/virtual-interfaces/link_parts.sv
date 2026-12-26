// The parts of a testbench for streams: each class works on any link_if.
package link_parts;
  typedef logic [7:0] word_t;

  // listing:sender
  class sender;
    virtual link_if   pins;
    mailbox #(word_t) to_send;

    function new(virtual link_if pins, mailbox#(word_t) to_send);
      this.pins = pins;
      this.to_send = to_send;
    endfunction

    task run();
      word_t word;

      forever begin
        to_send.get(word);
        repeat ($urandom_range(2)) @(pins.watch);
        pins.valid <= 1'b1;
        pins.data  <= word;
        do @(pins.watch); while (!pins.watch.ready);
        pins.valid <= 1'b0;
      end
    endtask
  endclass
  // end:sender

  // listing:receiver
  class receiver;
    virtual link_if pins;
    int percent;

    function new(virtual link_if pins, int percent);
      this.pins = pins;
      this.percent = percent;
    endfunction

    task run();
      forever begin
        @(pins.watch);
        pins.ready <= $urandom_range(99) < percent;
      end
    endtask
  endclass
  // end:receiver

  // listing:watcher
  class watcher;
    virtual link_if   pins;
    mailbox #(word_t) copies[$];

    function new(virtual link_if pins);
      this.pins = pins;
    endfunction

    task run();
      forever begin
        @(pins.watch);
        if (pins.watch.valid && pins.watch.ready)
          foreach (copies[i]) copies[i].put(pins.watch.data);
      end
    endtask
  endclass
  // end:watcher

  // listing:comparer
  class comparer;
    string name;
    mailbox #(word_t) went_in, came_out;
    int compared;

    function new(string name, watcher before_it, watcher after_it);
      this.name = name;
      went_in   = new();
      came_out  = new();
      before_it.copies.push_back(went_in);
      after_it.copies.push_back(came_out);
    endfunction

    task run(int words);
      word_t expected, actual;

      repeat (words) begin
        came_out.get(actual);
        assert (went_in.try_get(expected) > 0)
        else $error("%s: %h came out, but nothing was inside", name, actual);
        assert (actual == expected)
        else $error("%s: %h came out, expected %h", name, actual, expected);
        compared++;
      end
    endtask
  endclass
  // end:comparer
endpackage
