// A small tree of components that write down every phase they go through, and a test of the order.
`include "uvm_macros.svh"

package phase_tests;
  import uvm_pkg::*;

  string diary[$];

  // listing:diarist
  class diarist extends uvm_component;
    `uvm_component_utils(diarist)

    time busy = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void note(string entry);
      diary.push_back({entry, " ", get_name()});
      `uvm_info("DIARY", entry, UVM_LOW)
    endfunction

    virtual function void build_phase(uvm_phase phase);
      note("build");
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      note("connect");
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      note("run");
      #busy;
      note("ready");
      phase.drop_objection(this);
      #1us note("never");
    endtask

    virtual function void check_phase(uvm_phase phase);
      note("check");
    endfunction
    // end:diarist

    virtual function void end_of_elaboration_phase(uvm_phase phase);
      note("end_of_elaboration");
    endfunction

    virtual function void start_of_simulation_phase(uvm_phase phase);
      note("start_of_simulation");
    endfunction

    virtual function void extract_phase(uvm_phase phase);
      note("extract");
    endfunction

    virtual function void report_phase(uvm_phase phase);
      note("report");
    endfunction

    virtual function void final_phase(uvm_phase phase);
      note("final");
    endfunction
  endclass

  // listing:parent
  class parent_diarist extends diarist;
    `uvm_component_utils(parent_diarist)

    diarist left, right;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      left       = diarist::type_id::create("left", this);
      left.busy  = 30ns;
      right      = diarist::type_id::create("right", this);
      right.busy = 50ns;
    endfunction
  endclass
  // end:parent

  class order_test extends uvm_test;
    `uvm_component_utils(order_test)

    parent_diarist top;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      top = parent_diarist::type_id::create("top", this);
    endfunction

    function int place(string entry);
      int found[$] = diary.find_first_index(line) with (line == entry);
      if (found.size() == 0) `uvm_error("MISSING", {"nobody wrote ", entry})
      return found.size() == 0 ? -1 : found[0];
    endfunction

    function void in_order(string first, string second);
      if (place(first) >= place(second)) `uvm_error("ORDER", {first, " should come before ", second})
    endfunction

    // listing:order
    virtual function void report_phase(uvm_phase phase);
      in_order("build top", "build left");
      in_order("build right", "connect left");
      in_order("connect right", "connect top");
      in_order("connect top", "end_of_elaboration left");
      in_order("start_of_simulation top", "run left");
      in_order("ready left", "ready right");
      in_order("ready right", "extract left");
      in_order("extract top", "check left");
      foreach (diary[i])
        if (diary[i] == "never left") `uvm_error("ORDER", "a component outlived the run phase")
    endfunction
    // end:order
  endclass
endpackage
