// Bug: the sequence waits for an answer that the driver never gives.
`include "uvm_macros.svh"

package patient_tests;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_sequences::*;
  import watchers::*;
  import patient_envs::*;

  class polite_sequence extends counting_sequence;
    `uvm_object_utils(polite_sequence)

    function new(string name = "polite_sequence");
      super.new(name);
    endfunction

    virtual task body();
      super.body();
      get_response(rsp);
    endtask
  endclass

  // listing:words
  class words_test extends uvm_test;
    `uvm_component_utils(words_test)

    patient_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env = patient_env::type_id::create("env", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
      polite_sequence chosen = polite_sequence::type_id::create("chosen");
      chosen.words = 100;
      phase.raise_objection(this, "the sequence runs");
      chosen.start(env.first.sequencer);
      `uvm_info("SENT", "the sequence has ended", UVM_HIGH)
      phase.drop_objection(this, "the sequence has ended");
    endtask
  endclass
  // end:words

  // listing:alarm
  class alarm_test extends words_test;
    `uvm_component_utils(alarm_test)

    expected_error wrong_word;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
      super.end_of_elaboration_phase(phase);
      wrong_word = expected_error::type_id::create("wrong_word");
      wrong_word.id = "WORD";
      uvm_report_cb::add(env.fifo_check, wrong_word);
    endfunction

    virtual task run_phase(uvm_phase phase);
      stream_item sent = stream_item::type_id::create("sent");
      stream_item got = stream_item::type_id::create("got");
      phase.raise_objection(this, "the alarm is tested");
      sent.data = 8'h55;
      got.data  = 8'h54;
      env.fifo_check.write_in(sent);
      env.fifo_check.write_out(got);
      super.run_phase(phase);
      phase.drop_objection(this, "the alarm was tested");
    endtask

    virtual function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      if (wrong_word.heard != 1)
        `uvm_error("ALARM", $sformatf("a wrong word raised %0d errors, not 1", wrong_word.heard))
    endfunction
  endclass
  // end:alarm
endpackage
