// One environment for any block with a stream in and a stream out, used twice in a row.
`include "uvm_macros.svh"

package chain_tests;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;

  // listing:comparer
  class stream_comparer extends uvm_component;
    `uvm_component_utils(stream_comparer)

    mailbox #(stream_item) went_in, came_out;  // the monitors' mailboxes
    int compared = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      stream_item expected, actual;
      forever begin
        came_out.get(actual);
        if (went_in.try_get(expected) == 0) `uvm_error("EXTRA", "a word came out of an empty stage")
        else if (!actual.compare(expected))
          `uvm_error("WORD", $sformatf("%h came out, expected %h", actual.data, expected.data))
        compared++;
      end
    endtask

    virtual function void check_phase(uvm_phase phase);
      if (compared == 0) `uvm_error("EMPTY", "no word was compared")
      if (went_in.num() != 0)
        `uvm_error("INSIDE", $sformatf("%0d words went in and never came out", went_in.num()))
    endfunction

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("DONE", $sformatf("%0d words compared", compared), UVM_LOW)
    endfunction
  endclass
  // end:comparer

  // listing:stage
  class stage_env extends uvm_env;
    `uvm_component_utils(stage_env)

    stream_agent in_agent, out_agent;
    stream_comparer comparer;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      in_agent       = stream_agent::type_id::create("in_agent", this);
      out_agent      = stream_agent::type_id::create("out_agent", this);
      out_agent.side = TAKES;
      comparer       = stream_comparer::type_id::create("comparer", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      comparer.went_in  = in_agent.monitor.seen;
      comparer.came_out = out_agent.monitor.seen;
    endfunction
  endclass
  // end:stage

  // listing:chain
  class chain_env extends uvm_env;
    `uvm_component_utils(chain_env)

    stage_env fifo_stage, skid_stage;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(uvm_active_passive_enum)::set(
          this, "fifo_stage.out_agent", "is_active", UVM_PASSIVE);
      uvm_config_db#(uvm_active_passive_enum)::set(
          this, "skid_stage.in_agent", "is_active", UVM_PASSIVE);
      fifo_stage = stage_env::type_id::create("fifo_stage", this);
      skid_stage = stage_env::type_id::create("skid_stage", this);
    endfunction
  endclass
  // end:chain

  // listing:base
  virtual class chain_test extends uvm_test;
    chain_env env;
    int sent = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      super.build_phase(phase);
      root.set_timeout(200us);
      env = chain_env::type_id::create("env", this);
    endfunction

    virtual function void end_of_elaboration_phase(uvm_phase phase);
      uvm_root root = uvm_root::get();
      root.print_topology();
    endfunction

    // hand one word to the driver, and come back when the FIFO has taken it
    virtual task send(stream_item item);
      env.fifo_stage.in_agent.sequencer.execute_item(item);
      sent++;
    endtask

    pure virtual task send_all();

    virtual task run_phase(uvm_phase phase);
      realtime started;
      phase.raise_objection(this);
      started = $realtime;
      send_all();
      `uvm_info("SENT", $sformatf("%0d words sent in %0t", sent, $realtime - started), UVM_LOW)
      wait (env.skid_stage.comparer.compared >= sent);
      phase.drop_objection(this);
    endtask
  endclass
  // end:base

  // listing:tests
  class counting_test extends chain_test;
    `uvm_component_utils(counting_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(int)::set(this, "env.skid_stage.out_agent.taker", "one_in", 1);
    endfunction

    virtual task send_all();
      for (int i = 0; i < 256; i++) begin
        stream_item item = stream_item::type_id::create("item");
        item.data = 8'(i);
        item.gap  = 0;
        send(item);
      end
    endtask
  endclass

  class random_test extends chain_test;
    `uvm_component_utils(random_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(int)::set(this, "env.skid_stage.out_agent.taker", "one_in", 5);
    endfunction

    virtual task send_all();
      repeat (1000) begin
        stream_item item = stream_item::type_id::create("item");
        if (item.randomize() == 0) `uvm_fatal("RANDOM", "the constraints of the item conflict")
        send(item);
      end
    endtask
  endclass
  // end:tests
endpackage
