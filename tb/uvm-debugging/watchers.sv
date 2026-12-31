// A log of the words, a component that notices when nothing moves, and a catcher for an expected error.
`include "uvm_macros.svh"

package watchers;
  import uvm_pkg::*;
  import stream_items::*;

  // listing:log
  class word_log extends uvm_subscriber #(stream_item);
    `uvm_component_utils(word_log)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void write(stream_item t);
      `uvm_info("WORD", $sformatf("%h passed", t.data), UVM_HIGH)
    endfunction
  endclass
  // end:log

  // listing:stall
  class stall_watch extends uvm_component;
    `uvm_component_utils(stall_watch)

    localparam int PATIENCE = 100;  // cycles

    string names[$];  // of the links, set by the parent before this component's build phase
    virtual stream_if links[$];
    int passed[$];  // words over each link

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      foreach (names[i]) begin
        virtual stream_if link;
        if (!uvm_config_db#(virtual stream_if)::get(this, "", names[i], link))
          `uvm_fatal("WIRES", {"no interface was set for the link ", names[i]})
        links.push_back(link);
        passed.push_back(0);
      end
    endfunction

    virtual task run_phase(uvm_phase phase);
      virtual stream_if clock = links[0];
      int quiet = 0;
      while (clock.rst) @(clock.watch);
      while (quiet < PATIENCE) begin
        @(clock.watch);
        quiet++;
        foreach (links[i])
          if (links[i].watch.valid && links[i].watch.ready) begin
            passed[i]++;
            quiet = 0;
          end
      end
      explain(phase);
      `uvm_fatal("STALL", $sformatf("no word has moved for %0d cycles", PATIENCE))
    endtask
    // end:stall

    // listing:explain
    virtual function void explain(uvm_phase phase);
      uvm_object holders[$];
      uvm_objection objection = phase.get_objection();
      foreach (links[i]) begin
        string state = "at rest";
        if (links[i].watch.valid && !links[i].watch.ready) state = "the sender waits for ready";
        if (!links[i].watch.valid && links[i].watch.ready) state = "the receiver waits for a word";
        `uvm_info("LINK", $sformatf("%s: %0d words, %s", names[i], passed[i], state), UVM_NONE)
      end
      objection.get_objectors(holders);
      foreach (holders[i])
        if (objection.get_objection_count(holders[i]) > 0)
          `uvm_info("HOLDER", $sformatf("%s keeps the phase open", holders[i].get_full_name()), UVM_NONE)
    endfunction
    // end:explain
  endclass

  // listing:catcher
  class expected_error extends uvm_report_catcher;
    `uvm_object_utils(expected_error)

    string id;
    int heard = 0;

    function new(string name = "expected_error");
      super.new(name);
    endfunction

    virtual function action_e catch ();
      if (get_severity() == UVM_ERROR && get_id() == id) begin
        heard++;
        set_severity(UVM_INFO);
      end
      return THROW;
    endfunction
  endclass
  // end:catcher
endpackage
