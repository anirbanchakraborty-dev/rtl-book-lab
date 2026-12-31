// The parts at the wires: one agent asks, the other one takes the answers.
`include "uvm_macros.svh"

package calc_parts;
  import uvm_pkg::*;
  import calc_items::*;

  class question_driver extends uvm_driver #(question);
    `uvm_component_utils(question_driver)

    virtual calc_if wires;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual calc_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      while (wires.rst) @(wires.watch);
      forever begin
        seq_item_port.get_next_item(req);
        repeat (req.gap) @(wires.watch);
        wires.in_valid <= 1'b1;
        wires.in_label <= req.tag;
        wires.in_times <= req.times;
        wires.in_a     <= req.a;
        wires.in_b     <= req.b;
        do @(wires.watch); while (!wires.watch.in_ready);
        wires.in_valid <= 1'b0;
        seq_item_port.item_done();
      end
    endtask
  endclass

  // listing:question_monitor
  class question_monitor extends uvm_monitor;
    `uvm_component_utils(question_monitor)

    virtual calc_if wires;
    uvm_analysis_port #(question) seen;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new("seen", this);
      if (!uvm_config_db#(virtual calc_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        if (!wires.rst && wires.watch.in_valid && wires.watch.in_ready) begin
          question item = question::type_id::create("item");
          item.tag   = wires.watch.in_label;
          item.times = wires.watch.in_times;
          item.a     = wires.watch.in_a;
          item.b     = wires.watch.in_b;
          seen.write(item);
        end
      end
    endtask
  endclass
  // end:question_monitor

  class answer_monitor extends uvm_monitor;
    `uvm_component_utils(answer_monitor)

    virtual calc_if wires;
    uvm_analysis_port #(answer) seen;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new("seen", this);
      if (!uvm_config_db#(virtual calc_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        if (!wires.rst && wires.watch.out_valid && wires.watch.out_ready) begin
          answer item = answer::type_id::create("item");
          item.tag   = wires.watch.out_label;
          item.value = wires.watch.out_value;
          seen.write(item);
        end
      end
    endtask
  endclass

  class answer_taker extends uvm_component;
    `uvm_component_utils(answer_taker)

    virtual calc_if wires;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual calc_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        wires.out_ready <= $urandom_range(1, 3) != 1;
      end
    endtask
  endclass

  class question_agent extends uvm_agent;
    `uvm_component_utils(question_agent)

    uvm_sequencer #(question) sequencer;
    question_driver driver;
    question_monitor monitor;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sequencer = uvm_sequencer#(question)::type_id::create("sequencer", this);
      driver    = question_driver::type_id::create("driver", this);
      monitor   = question_monitor::type_id::create("monitor", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass

  class answer_agent extends uvm_agent;
    `uvm_component_utils(answer_agent)

    answer_taker taker;
    answer_monitor monitor;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      taker   = answer_taker::type_id::create("taker", this);
      monitor = answer_monitor::type_id::create("monitor", this);
    endfunction
  endclass
endpackage
