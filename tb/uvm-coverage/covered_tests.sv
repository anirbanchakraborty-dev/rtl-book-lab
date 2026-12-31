// Two tests with the same number of questions at most: one never looks at its coverage, one steers by it.
`include "uvm_macros.svh"

package covered_tests;
  import uvm_pkg::*;
  import calc_parts::*;
  import calc_envs::*;
  import calc_tests::*;
  import calc_coverage::*;
  import covered_envs::*;
  import steered_parts::*;

  // listing:base
  virtual class covered_test extends calc_test;
    localparam int ROUNDS = 40;

    recipe how;
    covered_env all;
    int asked;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    pure virtual function void prepare();
    pure virtual function bit enough();

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      calc_env::type_id::set_type_override(covered_env::get_type());
      answer_taker::type_id::set_type_override(recipe_taker::get_type());
      question_sequence::type_id::set_type_override(recipe_sequence::get_type());
      how = recipe::type_id::create("how");
      uvm_config_db#(recipe)::set(this, "env.answers.*", "how", how);
      super.build_phase(phase);
      root.set_timeout(1ms);
      if (!$cast(all, env)) `uvm_fatal("SWAP", "the environment has no coverage")
    endfunction
    // end:base

    // listing:rounds
    virtual task run_phase(uvm_phase phase);
      recipe_sequence steered;
      if (!$cast(steered, asks)) `uvm_fatal("SWAP", "the sequence does not follow a recipe")
      steered.how = how;
      phase.raise_objection(this);
      for (int round = 0; round < ROUNDS && !enough(); round++) begin
        prepare();
        asks.start(env.questions.sequencer);
        asked += asks.count;
        fork
          wait (env.compared() >= asked);
          #1us;
        join_any
        disable fork;
        `uvm_info("COVER", $sformatf("%0d questions: operands %0.1f, overtakes %0.1f", asked,
                                     all.cover_all.of_operands(), all.cover_all.of_overtakes()),
                  UVM_LOW)
      end
      phase.drop_objection(this);
    endtask
    // end:rounds
  endclass

  // listing:random
  class random_test extends covered_test;
    `uvm_component_utils(random_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void prepare();
    endfunction

    virtual function bit enough();
      return 0;
    endfunction
  endclass
  // end:random

  // listing:closing
  class closing_test extends covered_test;
    `uvm_component_utils(closing_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void prepare();
      if (all.cover_all.of_operands() < 100.0) begin
        how.corner   = 100;
        how.products = 50;
      end else begin
        how.corner      = 1;
        how.products    = 15;
        how.longest_gap = 0;
        how.taking      = 100;
      end
    endfunction

    virtual function bit enough();
      return all.cover_all.complete();
    endfunction

    virtual function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      if (!all.cover_all.complete())
        `uvm_error("COVER", $sformatf("not complete after %0d questions", asked))
    endfunction
  endclass
  // end:closing

endpackage
