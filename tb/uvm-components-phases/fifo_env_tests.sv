// Two tests that share one environment and differ only in how many words they send.
`include "uvm_macros.svh"

package fifo_env_tests;
  import uvm_pkg::*;
  import fifo_env::*;

  // listing:base
  virtual class fifo_test extends uvm_test;
    fifo_environment env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    pure virtual function int words();

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env = fifo_environment::type_id::create("env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      env.in_agent.sender.words = words();
      root.print_topology();
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      wait (env.comparer.compared == words());
      phase.drop_objection(this);
    endtask
  endclass
  // end:base

  // listing:tests
  class short_test extends fifo_test;
    `uvm_component_utils(short_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function int words();
      return 20;
    endfunction
  endclass

  class long_test extends fifo_test;
    `uvm_component_utils(long_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function int words();
      return 2000;
    endfunction
  endclass
  // end:tests
endpackage
