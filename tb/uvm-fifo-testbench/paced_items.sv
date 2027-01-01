// The items and the one sequence of the FIFO testbench. The gap is a pause at either end of the FIFO.
`include "uvm_macros.svh"

package paced_items;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_sequences::*;

  // listing:items
  class paced_item extends stream_item;
    `uvm_object_utils(paced_item)

    constraint short_gap {
      gap dist {
        0 := 3,
        [1 : 3] :/ 2,
        [4 : 12] :/ 1
      };
    }

    function new(string name = "paced_item");
      super.new(name);
    endfunction
  endclass

  class eager_item extends paced_item;
    `uvm_object_utils(eager_item)

    constraint eager {gap == 0;}

    function new(string name = "eager_item");
      super.new(name);
    endfunction
  endclass

  class slow_item extends paced_item;
    `uvm_object_utils(slow_item)

    constraint slow {gap >= 4;}

    function new(string name = "slow_item");
      super.new(name);
    endfunction
  endclass
  // end:items

  // listing:sequence
  class paced_sequence extends word_sequence;
    `uvm_object_utils(paced_sequence)

    int words = 200;

    function new(string name = "paced_sequence");
      super.new(name);
    endfunction

    virtual task body();
      repeat (words) begin
        paced_item item = paced_item::type_id::create("item", null, get_full_name());
        start_item(item);
        if (item.randomize() == 0) `uvm_fatal("RULES", "no item obeys the rules")
        finish_item(item);
        sent++;
      end
    endtask
  endclass
  // end:sequence
endpackage
