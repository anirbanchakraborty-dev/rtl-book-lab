// What the calculator is asked, and what it answers.
`include "uvm_macros.svh"

package calc_items;
  import uvm_pkg::*;

  // listing:items
  class question extends uvm_sequence_item;
    `uvm_object_utils(question)

    rand logic [3:0] tag;
    rand bit times;  // 1 asks for a * b, 0 for a + b
    rand logic [7:0] a, b;
    rand int unsigned gap;

    constraint short_gap {gap <= 3;}

    function new(string name = "question");
      super.new(name);
    endfunction

    virtual function string convert2string();
      return $sformatf("label %0d: %0d %s %0d", tag, a, times ? "times" : "plus", b);
    endfunction
  endclass

  class answer extends uvm_sequence_item;
    `uvm_object_utils(answer)

    logic [3:0] tag;
    logic [15:0] value;

    function new(string name = "answer");
      super.new(name);
    endfunction

    virtual function string convert2string();
      return $sformatf("label %0d: %0d", tag, value);
    endfunction
  endclass
  // end:items
endpackage
