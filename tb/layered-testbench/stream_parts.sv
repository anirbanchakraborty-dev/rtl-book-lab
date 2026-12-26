// The parts that know streams but no design: item, generator, source, sink and monitor.
package stream_parts;
  typedef logic [7:0] word_t;

  // listing:item
  class item;
    rand word_t data;
    rand int gap;

    constraint gaps {
      gap dist {
        0 := 3,
        [1 : 3] :/ 2,
        [4 : 12] :/ 1
      };
    }

    function item copy();
      copy = new();
      copy.data = data;
      copy.gap = gap;
    endfunction
  endclass
  // end:item

  // listing:kinds
  class eager_item extends item;
    constraint eager {gap == 0;}
  endclass

  class slow_item extends item;
    constraint slow {gap >= 4;}
  endclass
  // end:kinds

  // listing:generator
  class generator;
    item pattern;
    mailbox #(item) orders;

    function new();
      pattern = new();
      orders  = new();
    endfunction

    task run(int words);
      repeat (words) begin
        assert (pattern.randomize() != 0)
        else $fatal(1, "no item obeys the rules");
        orders.put(pattern.copy());
      end
    endtask
  endclass
  // end:generator

  // listing:source
  class source;
    virtual stream_if pins;
    mailbox #(item)   orders;

    function new(virtual stream_if pins, mailbox#(item) orders);
      this.pins   = pins;
      this.orders = orders;
    endfunction

    task run();
      item next;

      forever begin
        orders.get(next);
        repeat (next.gap) @(pins.watch);
        pins.valid <= 1'b1;
        pins.data  <= next.data;
        do @(pins.watch); while (!pins.watch.ready);
        pins.valid <= 1'b0;
      end
    endtask
  endclass
  // end:source

  // listing:sink
  class sink;
    virtual stream_if pins;
    mailbox #(item)   orders;

    function new(virtual stream_if pins, mailbox#(item) orders);
      this.pins   = pins;
      this.orders = orders;
    endfunction

    task run();
      item next;

      forever begin
        orders.get(next);
        repeat (next.gap) @(pins.watch);
        pins.ready <= 1'b1;
        do @(pins.watch); while (!pins.watch.valid);
        pins.ready <= 1'b0;
      end
    endtask
  endclass
  // end:sink

  // listing:monitor
  class monitor;
    virtual stream_if pins;
    mailbox #(word_t) copies[$];

    function new(virtual stream_if pins);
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
  // end:monitor
endpackage
