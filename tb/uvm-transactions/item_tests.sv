// Three UVM tests of objects: what copy, clone and compare do, what a burst copies, and the cost.
`include "uvm_macros.svh"

package item_tests;
  import uvm_pkg::*;
  import fifo_items::*;

  import "DPI-C" function longint cpu_microseconds();

  virtual class item_test extends uvm_test;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    // listing:expect
    function void expect_that(bit holds, string claim);
      if (holds) `uvm_info("HOLDS", claim, UVM_LOW)
      else `uvm_error("BROKEN", claim)
    endfunction
    // end:expect
  endclass

  class object_test extends item_test;
    `uvm_component_utils(object_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    // listing:object-test
    virtual task run_phase(uvm_phase phase);
      fifo_item first, alias_of_first, second, third;
      phase.raise_objection(this);

      first = fifo_item::type_id::create("first");
      first.data = 8'h5a;
      first.gap = 3;
      alias_of_first = first;
      second = fifo_item::type_id::create("second");
      second.copy(first);
      if (!$cast(third, first.clone())) `uvm_fatal("CLONE", "the clone has another type")

      expect_that(second.compare(first), "a copy compares equal");
      expect_that(second != first, "the operator == compares handles");
      expect_that(second.gap == 3, "a copy carries the gap");
      expect_that(third.compare(first), "a clone compares equal");
      expect_that(second.get_name() == "second", "a copy keeps its own name");

      first.data = 8'h5b;
      expect_that(alias_of_first.data == 8'h5b, "a second handle sees the change");
      expect_that(second.data == 8'h5a && third.data == 8'h5a, "the copy and the clone do not");

      second.copy(first);
      second.gap = 5;
      expect_that(second.compare(first), "two items that differ only in the gap are equal");
      `uvm_info("ITEM", second.convert2string(), UVM_LOW)
      second.print();

      second.data = 8'hff;
      expect_that(!second.compare(first), "two items with different data are not");
      check_macros();
      phase.drop_objection(this);
    endtask
    // end:object-test

    // listing:macro-test
    function void check_macros();
      macro_item left = macro_item::type_id::create("left");
      macro_item right = macro_item::type_id::create("right");
      left.data = 8'h5b;
      left.gap  = 3;
      right.copy(left);
      right.gap = 5;
      expect_that(right.compare(left), "the macros leave the gap out as well");
      right.data = 8'hff;
      expect_that(!right.compare(left), "the macros find the wrong data");
    endfunction
    // end:macro-test
  endclass

  class burst_test extends item_test;
    `uvm_component_utils(burst_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    // listing:burst-test
    virtual task run_phase(uvm_phase phase);
      fifo_burst sent = fifo_burst::type_id::create("sent");
      fifo_burst kept = fifo_burst::type_id::create("kept");
      phase.raise_objection(this);
      for (int i = 0; i < 4; i++) begin
        fifo_item item = fifo_item::type_id::create($sformatf("item%0d", i));
        if (!item.randomize()) `uvm_fatal("RANDOM", "no value meets the constraints")
        sent.items.push_back(item);
      end
      kept.copy(sent);
      expect_that(kept.compare(sent), "a copied burst compares equal");
      sent.items[2].data ^= 8'h01;
      expect_that(!kept.compare(sent), "a change to the original leaves the copy alone");
      phase.drop_objection(this);
    endtask
    // end:burst-test
  endclass

  // listing:cost
  class stopwatch #(type T = fifo_item);
    static function void measure(string what, int times);
      T one = T::type_id::create("one");
      T two = T::type_id::create("two");
      int equal = 0;
      longint start, copied, compared;
      start = cpu_microseconds();
      for (int i = 0; i < times; i++) begin
        one.data = 8'(i);
        two.copy(one);
      end
      copied = cpu_microseconds();
      for (int i = 0; i < times; i++) if (two.compare(one)) equal++;
      compared = cpu_microseconds();
      if (equal != times) `uvm_error("COST", "a comparison went wrong")
      `uvm_info("COST", $sformatf("%s: copy %0d ns, compare %0d ns", what,
          (copied - start) * 1000 / longint'(times),
          (compared - copied) * 1000 / longint'(times)), UVM_LOW)
    endfunction
  endclass
  // end:cost

  class cost_test extends item_test;
    `uvm_component_utils(cost_test)

    // The same two methods, called without the library around them.
    // listing:direct
    function void measure_direct(int times);
      fifo_item one = fifo_item::type_id::create("one");
      fifo_item two = fifo_item::type_id::create("two");
      int equal = 0;
      longint start, copied, compared;
      start = cpu_microseconds();
      for (int i = 0; i < times; i++) begin
        one.data = 8'(i);
        two.do_copy(one);
      end
      copied = cpu_microseconds();
      for (int i = 0; i < times; i++) if (two.do_compare(one, null)) equal++;
      compared = cpu_microseconds();
      // end:direct
      if (equal != times) `uvm_error("COST", "a comparison went wrong")
      `uvm_info("COST", $sformatf("without the library: copy %0d ns, compare %0d ns",
          (copied - start) * 1000 / longint'(times),
          (compared - copied) * 1000 / longint'(times)), UVM_LOW)
    endfunction

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      repeat (3) begin
        stopwatch#(fifo_item)::measure("methods written by hand", 200_000);
        stopwatch#(macro_item)::measure("field macros", 200_000);
        measure_direct(2_000_000);
      end
      phase.drop_objection(this);
    endtask
  endclass
endpackage
