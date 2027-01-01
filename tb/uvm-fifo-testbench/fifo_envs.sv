// The environment of the FIFO: two agents, a comparer, a level watcher and a stall watcher.
`include "uvm_macros.svh"

package fifo_envs;
  import uvm_pkg::*;
  import stream_parts::*;
  import link_parts::*;
  import listeners::*;
  import watchers::*;
  import fifo_parts::*;

  // listing:env
  class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    link_agent before_it, after_it;
    link_comparer compares;
    level_watch levels;
    stall_watch stall;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      set_inst_override_by_type("after_it.driver", stream_driver::get_type(), pause_driver::get_type());
      before_it = link_agent::type_id::create("before_it", this);
      after_it  = link_agent::type_id::create("after_it", this);
      compares  = link_comparer::type_id::create("compares", this);
      levels    = level_watch::type_id::create("levels", this);
      stall     = stall_watch::type_id::create("stall", this);
      stall.names = '{"before_it", "after_it"};
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      before_it.seen.connect(compares.went_in);
      after_it.seen.connect(compares.came_out);
    endfunction
  endclass
  // end:env
endpackage
