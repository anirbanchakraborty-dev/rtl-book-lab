// Planted fault: the plan is stored under a path that no component has.
// Four tests on one environment. None of them changes a file of the environment.
`include "uvm_macros.svh"

package swap_tests;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;
  import stream_sequences::*;
  import listeners::*;
  import link_envs::*;
  import link_tests::*;
  import swapped_parts::*;

  // listing:plain
  class plain_test extends link_test;
    `uvm_component_utils(plain_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return sparse_sequence::type_id::create("chosen");
    endfunction
  endclass
  // end:plain

  // listing:eager
  class eager_test extends plain_test;
    `uvm_component_utils(eager_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      stream_item::type_id::set_type_override(eager_item::get_type());
      super.build_phase(phase);
    endfunction
  endclass
  // end:eager

  // listing:pulse
  class pulse_test extends plain_test;
    `uvm_component_utils(pulse_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      taker_plan plan = taker_plan::type_id::create("plan");
      plan.open   = 4;
      plan.closed = 12;
      uvm_config_db#(taker_plan)::set(this, "env.last.takers", "plan", plan);

      stream_taker::type_id::set_type_override(pulse_taker::get_type());
      link_comparer::type_id::set_inst_override(timed_comparer::get_type(), "env.fifo_check", this);
      super.build_phase(phase);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
      timed_comparer timed;
      super.end_of_elaboration_phase(phase);
      if (!$cast(timed, env.fifo_check)) `uvm_error("SWAP", "fifo_check was not replaced")
    endfunction
  endclass
  // end:pulse

  // listing:hasty
  class hasty_test extends link_test;
    `uvm_component_utils(hasty_test)

    planned_faults faults;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return counting_sequence::type_id::create("chosen");
    endfunction

    virtual function void build_phase(uvm_phase phase);
      stream_driver::type_id::set_type_override(hasty_driver::get_type());
      faults = planned_faults::type_id::create("faults");
      uvm_report_cb::add(null, faults);
      super.build_phase(phase);
    endfunction

    // Lost words never arrive, so the test waits for a time and not for a count.
    virtual task run_phase(uvm_phase phase);
      word_sequence chosen = choose();
      phase.raise_objection(this);
      chosen.start(env.first.sequencer);
      #1us;
      phase.drop_objection(this);
    endtask

    virtual function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      if (faults.caught == 0) `uvm_error("PLANNED", "the driver broke the rule and nobody noticed")
      else `uvm_info("PLANNED", $sformatf("the rule was broken %0d times", faults.caught), UVM_LOW)
    endfunction
  endclass
  // end:hasty
endpackage
