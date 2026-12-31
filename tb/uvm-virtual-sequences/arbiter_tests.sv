// One test for each plan.
`include "uvm_macros.svh"

package arbiter_tests;
  import uvm_pkg::*;
  import arbiter_envs::*;
  import arbiter_plans::*;

  // listing:base
  virtual class arbiter_test extends uvm_test;
    arbiter_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    pure virtual function arbiter_plan choose();

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env = arbiter_env::type_id::create("env", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
      arbiter_plan plan = choose();
      phase.raise_objection(this);
      plan.start(env.sequencer);
      wait (env.board.delivered >= plan.planned);
      `uvm_info("PLAN", $sformatf("%0d words delivered", env.board.delivered), UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
  // end:base

  class apart_test extends arbiter_test;
    `uvm_component_utils(apart_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function arbiter_plan choose();
      return apart_plan::type_id::create("plan");
    endfunction
  endclass

  // listing:meeting
  class meeting_test extends arbiter_test;
    `uvm_component_utils(meeting_test)

    meeting_plan plan;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function arbiter_plan choose();
      plan = meeting_plan::type_id::create("plan");
      return plan;
    endfunction

    // The plan is worth nothing if the inputs did not meet.
    virtual function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      if (env.turns.together < plan.rounds)
        `uvm_error("MEET", $sformatf("%0d rounds, but all inputs asked in only %0d cycles",
                                     plan.rounds, env.turns.together))
    endfunction
  endclass
  // end:meeting

  class crowd_test extends arbiter_test;
    `uvm_component_utils(crowd_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function arbiter_plan choose();
      return crowd_plan::type_id::create("plan");
    endfunction
  endclass
endpackage
