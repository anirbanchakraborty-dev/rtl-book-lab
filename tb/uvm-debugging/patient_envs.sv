// The environment of link_env, with a watcher, and with an end that waits for the last word.
`include "uvm_macros.svh"

package patient_envs;
  import uvm_pkg::*;
  import link_envs::*;
  import watchers::*;

  // listing:env
  class patient_env extends link_env;
    `uvm_component_utils(patient_env)

    stall_watch stall;
    word_log first_log, middle_log, last_log;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      stall = stall_watch::type_id::create("stall", this);
      first_log = word_log::type_id::create("first_log", this);
      middle_log = word_log::type_id::create("middle_log", this);
      last_log = word_log::type_id::create("last_log", this);
      stall.names = '{"first", "middle", "last"};
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      first.seen.connect(first_log.analysis_export);
      middle.seen.connect(middle_log.analysis_export);
      last.seen.connect(last_log.analysis_export);
    endfunction

    virtual function bit empty();
      return fifo_check.inside_now.size() == 0 && skid_check.inside_now.size() == 0;
    endfunction

    virtual function void phase_ready_to_end(uvm_phase phase);
      if (phase.get_name() != "run" || empty()) return;
      phase.raise_objection(this, "words are still inside");
      fork
        begin
          while (!empty()) @(stall.links[0].watch);
          phase.drop_objection(this, "all words are out");
        end
      join_none
    endfunction
  endclass
  // end:env
endpackage
