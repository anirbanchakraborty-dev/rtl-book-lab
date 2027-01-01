// What is new for this FIFO: a driver for its output, and a component that watches its level.
`include "uvm_macros.svh"

package fifo_parts;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;
  import fifo_coverage::*;

  // listing:pauses
  // Takes one word for each item, after as many idle cycles as the item says.
  class pause_driver extends stream_driver;
    `uvm_component_utils(pause_driver)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task send(stream_item item);
      repeat (item.gap) @(wires.watch);
      wires.ready <= 1'b1;
      do @(wires.watch); while (!wires.watch.valid);
      wires.ready <= 1'b0;
    endtask
  endclass
  // end:pauses

  // listing:level
  class level_watch extends uvm_component;
    `uvm_component_utils(level_watch)

    virtual stream_if before_it, after_it;
    fifo_cover seen;
    int depth = 8;
    int level = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new();
      void'(uvm_config_db#(int)::get(this, "", "depth", depth));
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "before_it", before_it) ||
          !uvm_config_db#(virtual stream_if)::get(this, "", "after_it", after_it))
        `uvm_fatal("WIRES", "an interface was not set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      while (before_it.rst) @(before_it.watch);
      forever begin
        bit enters, leaves;
        @(before_it.watch);
        if (before_it.watch.ready !== (level < depth))
          `uvm_error("READY", $sformatf("in_ready is %b with %0d words inside", before_it.watch.ready, level))
        else if (after_it.watch.valid !== (level > 0))
          `uvm_error("VALID", $sformatf("out_valid is %b with %0d words inside", after_it.watch.valid, level))
        else begin
          // A move of a faulty FIFO may be illegal in the cross, and Verilator stops at such a sample.
          seen.moves.sample(level, before_it.watch.valid && before_it.watch.ready,
                            after_it.watch.valid && after_it.watch.ready);
        end
        enters = before_it.watch.valid && before_it.watch.ready;
        leaves = after_it.watch.valid && after_it.watch.ready;
        level += int'(enters) - int'(leaves);
      end
    endtask

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("MOVES", $sformatf("%0.1f percent of the moves", seen.moves.get_inst_coverage()), UVM_LOW)
    endfunction
  endclass
  // end:level
endpackage
