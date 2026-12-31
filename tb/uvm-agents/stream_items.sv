// One word on its way through a link, in the form a UVM driver accepts.
`include "uvm_macros.svh"

package stream_items;
  import uvm_pkg::*;

  // listing:item
  class stream_item extends uvm_sequence_item;
    `uvm_object_utils(stream_item)

    rand logic [7:0] data;
    rand int unsigned gap;  // idle cycles before the word is offered

    constraint short_gap {gap <= 5;}

    function new(string name = "stream_item");
      super.new(name);
    endfunction

    virtual function void do_copy(uvm_object rhs);
      stream_item other;
      super.do_copy(rhs);
      if ($cast(other, rhs) == 0) `uvm_fatal("COPY", "the object is not a stream_item")
      data = other.data;
      gap  = other.gap;
    endfunction

    virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
      stream_item other;
      if ($cast(other, rhs) == 0) return 0;
      return super.do_compare(rhs, comparer) && data === other.data;
    endfunction

    virtual function string convert2string();
      return $sformatf("%h after %0d idle cycles", data, gap);
    endfunction
  endclass
  // end:item
endpackage
