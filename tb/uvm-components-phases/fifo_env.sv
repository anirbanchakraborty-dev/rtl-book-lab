// The components of the FIFO's testbench: two agents, a comparer, and the environment that holds them.
`include "uvm_macros.svh"

package fifo_env;
  import uvm_pkg::*;
  import fifo_items::*;

  // listing:sender
  class word_sender extends uvm_component;
    `uvm_component_utils(word_sender)

    virtual stream_if wires;
    int words = 0;  // how many to send, set by the test

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      while (wires.rst) @(wires.watch);
      repeat (words) begin
        fifo_item item = fifo_item::type_id::create("item");
        if (item.randomize() == 0) `uvm_fatal("RANDOM", "the constraints of the item conflict")
        repeat (item.gap) @(wires.watch);
        wires.valid <= 1'b1;
        wires.data  <= item.data;
        do @(wires.watch); while (!wires.watch.ready);
        wires.valid <= 1'b0;
      end
    endtask
  endclass
  // end:sender

  // listing:taker
  class word_taker extends uvm_component;
    `uvm_component_utils(word_taker)

    virtual stream_if wires;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        wires.ready <= $urandom_range(0, 2) == 0;
      end
    endtask
  endclass
  // end:taker

  // listing:monitor
  class word_monitor extends uvm_component;
    `uvm_component_utils(word_monitor)

    virtual stream_if wires;
    mailbox #(fifo_item) seen;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new;
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        if (!wires.rst && wires.watch.valid && wires.watch.ready) begin
          fifo_item item = fifo_item::type_id::create("item");
          item.data = wires.watch.data;
          seen.put(item);
        end
      end
    endtask
  endclass
  // end:monitor

  // listing:agent
  class word_agent extends uvm_component;
    `uvm_component_utils(word_agent)

    bit sends = 0;  // set by the parent before this component's build phase
    word_monitor monitor;
    word_sender sender;
    word_taker taker;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      monitor = word_monitor::type_id::create("monitor", this);
      if (sends) sender = word_sender::type_id::create("sender", this);
      else taker = word_taker::type_id::create("taker", this);
    endfunction
  endclass
  // end:agent

  // listing:comparer
  class word_comparer extends uvm_component;
    `uvm_component_utils(word_comparer)

    mailbox #(fifo_item) went_in, came_out;  // the monitors' mailboxes
    int compared = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      fifo_item expected, actual;
      forever begin
        came_out.get(actual);
        if (went_in.try_get(expected) == 0) `uvm_error("EXTRA", "a word came out of an empty FIFO")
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

  // listing:environment
  class fifo_environment extends uvm_env;
    `uvm_component_utils(fifo_environment)

    word_agent in_agent, out_agent;
    word_comparer comparer;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      in_agent       = word_agent::type_id::create("in_agent", this);
      in_agent.sends = 1;
      out_agent      = word_agent::type_id::create("out_agent", this);
      comparer       = word_comparer::type_id::create("comparer", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      comparer.went_in  = in_agent.monitor.seen;
      comparer.came_out = out_agent.monitor.seen;
    endfunction
  endclass
  // end:environment
endpackage
