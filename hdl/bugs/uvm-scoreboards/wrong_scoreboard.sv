// Planted fault: the mixed questions are compared in line.
// The questions, and one test for each scoreboard.
`include "uvm_macros.svh"

package calc_tests;
  import uvm_pkg::*;
  import calc_items::*;
  import calc_envs::*;

  // listing:sequence
  class question_sequence extends uvm_sequence #(question);
    `uvm_object_utils(question_sequence)

    int count = 400;
    int products = 30;  // out of a hundred questions

    function new(string name = "question_sequence");
      super.new(name);
    endfunction

    virtual task body();
      for (int i = 0; i < count; i++) begin
        bit product = $urandom_range(1, 100) <= products;
        req = question::type_id::create("req");
        start_item(req);
        if (req.randomize() with {
              tag == i[3:0];
              times == product;
            } == 0)
          `uvm_fatal("RANDOM", "the constraints contradict each other")
        finish_item(req);
      end
    endtask
  endclass
  // end:sequence

  // listing:base
  virtual class calc_test extends uvm_test;
    calc_env env;
    question_sequence asks;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env  = calc_env::type_id::create("env", this);
      asks = question_sequence::type_id::create("asks");
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      asks.start(env.questions.sequencer);
      fork
        wait (env.compared() >= asks.count);
        #1us;
      join_any
      disable fork;
      phase.drop_objection(this);
    endtask
  endclass
  // end:base

  // listing:tests
  class products_test extends calc_test;
    `uvm_component_utils(products_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env.in_line   = 1;
      asks.products = 30;
    endfunction
  endclass

  class mixed_test extends calc_test;
    `uvm_component_utils(mixed_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void check_phase(uvm_phase phase);
      if (env.by_label.overtook == 0)
        `uvm_error("REACH", "no answer overtook another one, so the order was never tested")
    endfunction
  endclass
  // end:tests
endpackage
