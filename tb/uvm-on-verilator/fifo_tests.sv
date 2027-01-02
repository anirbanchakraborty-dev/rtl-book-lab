// Two UVM tests of the FIFO, and the class with what both of them need.
`include "uvm_macros.svh"

package fifo_tests;
  import uvm_pkg::*;

  typedef logic [7:0] word_t;

  // listing:base
  virtual class fifo_test extends uvm_test;
    virtual stream_if before_it, after_it;
    int compared = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      root.set_timeout(20us);
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "before_it", before_it))
        `uvm_fatal("WIRES", "nobody has set before_it")
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "after_it", after_it))
        `uvm_fatal("WIRES", "nobody has set after_it")
    endfunction

    virtual function void check_phase(uvm_phase phase);
      if (compared == 0) `uvm_error("EMPTY", "no word was compared")
    endfunction
    // end:base

    // listing:words
    task wait_for_reset();
      while (before_it.rst) @(before_it.watch);
    endtask

    task put(word_t word);
      before_it.valid <= 1'b1;
      before_it.data  <= word;
      do @(before_it.watch); while (!before_it.watch.ready);
      before_it.valid <= 1'b0;
    endtask

    task take(word_t expected);
      after_it.ready <= 1'b1;
      do @(after_it.watch); while (!after_it.watch.valid);
      after_it.ready <= 1'b0;
      compared++;
      if (after_it.watch.data !== expected)
        `uvm_error("WORD", $sformatf("%h came out, expected %h", after_it.watch.data, expected))
    endtask
  endclass
  // end:words

  // listing:single
  class single_test extends fifo_test;
    `uvm_component_utils(single_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      wait_for_reset();
      for (int i = 0; i < 20; i++) begin
        fork
          put(word_t'('h40 + i));
          take(word_t'('h40 + i));  // waiting before the word is there
        join
      end
      `uvm_info("DONE", $sformatf("%0d words compared", compared), UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
  // end:single

  // listing:fill
  class fill_test extends fifo_test;
    `uvm_component_utils(fill_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      wait_for_reset();
      fork
        for (int i = 0; i < 12; i++) put(word_t'('h10 + i));
        begin
          repeat (15) @(after_it.watch);  // long enough for the FIFO to fill
          for (int i = 0; i < 12; i++) take(word_t'('h10 + i));
        end
      join
      `uvm_info("DONE", $sformatf("%0d words compared", compared), UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
  // end:fill
endpackage
