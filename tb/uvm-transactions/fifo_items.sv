// The FIFO's word as a UVM object, and a burst of such words.
`include "uvm_macros.svh"

package fifo_items;
  import uvm_pkg::*;

  // listing:item
  class fifo_item extends uvm_object;
    `uvm_object_utils(fifo_item)

    rand logic [7:0] data;
    rand int unsigned gap;  // clock cycles to wait before the word is offered

    constraint short_gap {gap inside {[0 : 5]};}

    function new(string name = "fifo_item");
      super.new(name);
    endfunction
    // end:item

    // listing:copy
    virtual function void do_copy(uvm_object rhs);
      fifo_item that;
      if (!$cast(that, rhs)) begin
        `uvm_fatal("COPY", "the object to copy from is no fifo_item")
        return;
      end
      super.do_copy(rhs);
      data = that.data;
      gap  = that.gap;
    endfunction
    // end:copy

    // listing:compare
    virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
      fifo_item that;
      if (!$cast(that, rhs)) return 0;
      // gap is left out on purpose: no wire of the FIFO carries it
      return super.do_compare(rhs, comparer) && data === that.data;
    endfunction
    // end:compare

    // listing:print
    virtual function string convert2string();
      return $sformatf("data %h after %0d cycles", data, gap);
    endfunction

    virtual function void do_print(uvm_printer printer);
      super.do_print(printer);
      printer.print_field_int("data", data, $bits(data), UVM_HEX);
      printer.print_field_int("gap", gap, $bits(gap), UVM_DEC);
    endfunction
    // end:print
  endclass

  // listing:macros
  class macro_item extends uvm_object;
    rand logic [7:0] data;
    rand int unsigned gap;

    `uvm_object_utils_begin(macro_item)
      `uvm_field_int(data, UVM_DEFAULT | UVM_HEX)
      `uvm_field_int(gap, UVM_DEFAULT | UVM_DEC | UVM_NOCOMPARE)
    `uvm_object_utils_end

    function new(string name = "macro_item");
      super.new(name);
    endfunction
  endclass
  // end:macros

  // listing:burst
  class fifo_burst extends uvm_object;
    `uvm_object_utils(fifo_burst)

    fifo_item items[$];

    function new(string name = "fifo_burst");
      super.new(name);
    endfunction

    virtual function void do_copy(uvm_object rhs);
      fifo_burst that;
      if (!$cast(that, rhs)) begin
        `uvm_fatal("COPY", "the object to copy from is no fifo_burst")
        return;
      end
      super.do_copy(rhs);
      items.delete();
      foreach (that.items[i]) begin
        fifo_item twin;
        if (!$cast(twin, that.items[i].clone())) `uvm_fatal("COPY", "an item has another type")
        items.push_back(twin);
      end
    endfunction

    virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
      fifo_burst that;
      if (!$cast(that, rhs)) return 0;
      if (!super.do_compare(rhs, comparer) || items.size() != that.items.size()) return 0;
      foreach (items[i]) if (!items[i].compare(that.items[i], comparer)) return 0;
      return 1;
    endfunction
  endclass
  // end:burst
endpackage
