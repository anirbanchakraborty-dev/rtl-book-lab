// Four tests, which differ only in the items that the factory makes for the two sequencers.
`include "uvm_macros.svh"

package fifo_tests;
  import uvm_pkg::*;
  import paced_items::*;
  import fifo_envs::*;

  // listing:random
  class random_test extends uvm_test;
    `uvm_component_utils(random_test)

    fifo_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = fifo_env::type_id::create("env", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
      paced_sequence words = paced_sequence::type_id::create("words");
      paced_sequence pauses = paced_sequence::type_id::create("pauses");
      uvm_objection objection = phase.get_objection();
      objection.set_drain_time(this, 50ns);  // five more cycles, in which no word may come
      phase.raise_objection(this);
      fork
        words.start(env.before_it.sequencer);
        pauses.start(env.after_it.sequencer);
      join
      phase.drop_objection(this);
    endtask
  endclass
  // end:random

  // listing:tests
  class stream_test extends random_test;
    `uvm_component_utils(stream_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      set_inst_override_by_type("env.before_it.sequencer.*", paced_item::get_type(), eager_item::get_type());
      set_inst_override_by_type("env.after_it.sequencer.*", paced_item::get_type(), eager_item::get_type());
      super.build_phase(phase);
    endfunction
  endclass

  class fill_test extends random_test;
    `uvm_component_utils(fill_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      set_inst_override_by_type("env.before_it.sequencer.*", paced_item::get_type(), eager_item::get_type());
      set_inst_override_by_type("env.after_it.sequencer.*", paced_item::get_type(), slow_item::get_type());
      super.build_phase(phase);
    endfunction
  endclass

  class drain_test extends random_test;
    `uvm_component_utils(drain_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      set_inst_override_by_type("env.before_it.sequencer.*", paced_item::get_type(), slow_item::get_type());
      set_inst_override_by_type("env.after_it.sequencer.*", paced_item::get_type(), eager_item::get_type());
      super.build_phase(phase);
    endfunction
  endclass
  // end:tests
endpackage
