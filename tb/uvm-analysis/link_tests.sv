// The tests: one sequence each, on the environment of link_env.
`include "uvm_macros.svh"

package link_tests;
  import uvm_pkg::*;
  import link_envs::*;
  import stream_sequences::*;

  // listing:base
  virtual class link_test extends uvm_test;
    link_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    pure virtual function word_sequence choose();

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env = link_env::type_id::create("env", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
      word_sequence chosen = choose();
      phase.raise_objection(this);
      chosen.start(env.first.sequencer);
      wait (env.skid_check.compared >= chosen.sent);
      phase.drop_objection(this);
    endtask
  endclass
  // end:base

  class sparse_test extends link_test;
    `uvm_component_utils(sparse_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return sparse_sequence::type_id::create("chosen");
    endfunction
  endclass

  class steady_test extends link_test;
    `uvm_component_utils(steady_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return counting_sequence::type_id::create("chosen");
    endfunction
  endclass
endpackage
