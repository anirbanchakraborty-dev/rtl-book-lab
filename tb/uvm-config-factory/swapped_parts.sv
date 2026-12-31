// Parts that a test can put in the place of the usual ones.
`include "uvm_macros.svh"

package swapped_parts;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;
  import listeners::*;

  // listing:item
  // A word that is offered at once.
  class eager_item extends stream_item;
    `uvm_object_utils(eager_item)

    constraint short_gap {gap == 0;}

    function new(string name = "eager_item");
      super.new(name);
    endfunction
  endclass
  // end:item

  // listing:driver
  // A driver that takes its word back after one cycle, accepted or not.
  class hasty_driver extends stream_driver;
    `uvm_component_utils(hasty_driver)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task send(stream_item item);
      repeat (item.gap) @(wires.watch);
      wires.valid <= 1'b1;
      wires.data  <= item.data;
      @(wires.watch);
      wires.valid <= 1'b0;
      wires.data  <= 8'($urandom);
    endtask
  endclass
  // end:driver

  // listing:plan
  class taker_plan extends uvm_object;
    `uvm_object_utils(taker_plan)

    int open   = 1;  // cycles with ready high
    int closed = 1;  // cycles with ready low, after them

    function new(string name = "taker_plan");
      super.new(name);
    endfunction
  endclass
  // end:plan

  // listing:taker
  // A taker that opens and closes at fixed times, as its plan says.
  class pulse_taker extends stream_taker;
    `uvm_component_utils(pulse_taker)

    taker_plan plan;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(taker_plan)::get(this, "", "plan", plan))
        `uvm_fatal("PLAN", "no plan was set for this taker")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        wires.ready <= 1'b1;
        repeat (plan.open) @(wires.watch);
        wires.ready <= 1'b0;
        repeat (plan.closed) @(wires.watch);
      end
    endtask
  endclass
  // end:taker

  // listing:comparer
  // The comparer with one more check: no word may stay inside for too long.
  class timed_comparer extends link_comparer;
    `uvm_component_utils(timed_comparer)

    realtime limit = 1us;
    realtime entered[$];
    realtime longest = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void write_in(stream_item t);
      entered.push_back($realtime);
      super.write_in(t);
    endfunction

    virtual function void write_out(stream_item t);
      if (entered.size() != 0) begin
        realtime stay = $realtime - entered.pop_front();
        if (stay > longest) longest = stay;
        if (stay > limit) `uvm_error("LATE", $sformatf("%h stayed inside for %0t", t.data, stay))
      end
      super.write_out(t);
    endfunction

    virtual function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("STAY", $sformatf("the longest stay was %0t", longest), UVM_LOW)
    endfunction
  endclass
  // end:comparer

  // listing:catcher
  // Takes the reports of a broken rule out of the log and counts them.
  class planned_faults extends uvm_report_catcher;
    `uvm_object_utils(planned_faults)

    int caught = 0;

    function new(string name = "planned_faults");
      super.new(name);
    endfunction

    virtual function action_e catch();
      if (get_severity() != UVM_ERROR || get_id() != "HELD") return THROW;
      caught++;
      return CAUGHT;
    endfunction
  endclass
  // end:catcher
endpackage
