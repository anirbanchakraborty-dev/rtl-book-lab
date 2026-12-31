// An agent for any link with valid and ready: it can send, take, or only watch.
`include "uvm_macros.svh"

package stream_parts;
  import uvm_pkg::*;
  import stream_items::*;

  // listing:driver
  class stream_driver extends uvm_driver #(stream_item);
    `uvm_component_utils(stream_driver)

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
      while (wires.rst) @(wires.watch);
      forever begin
        seq_item_port.get_next_item(req);
        send(req);
        seq_item_port.item_done();
      end
    endtask

    virtual task send(stream_item item);
      repeat (item.gap) @(wires.watch);
      wires.valid <= 1'b1;
      wires.data  <= item.data;
      do @(wires.watch); while (!wires.watch.ready);
      wires.valid <= 1'b0;
      wires.data  <= 8'($urandom);  // rubbish, which no one may use
    endtask
  endclass
  // end:driver

  // listing:taker
  class stream_taker extends uvm_component;
    `uvm_component_utils(stream_taker)

    virtual stream_if wires;
    int one_in = 3;  // ready is high in one cycle out of this many

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      void'(uvm_config_db#(int)::get(this, "", "one_in", one_in));
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        wires.ready <= $urandom_range(1, one_in) == 1;
      end
    endtask
  endclass
  // end:taker

  // listing:monitor
  class stream_monitor extends uvm_monitor;
    `uvm_component_utils(stream_monitor)

    virtual stream_if wires;
    mailbox #(stream_item) seen;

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
          stream_item item = stream_item::type_id::create("item");
          item.data = wires.watch.data;
          seen.put(item);
        end
      end
    endtask
  endclass
  // end:monitor

  // listing:agent
  typedef enum {
    SENDS,
    TAKES
  } side_e;

  class stream_agent extends uvm_agent;
    `uvm_component_utils(stream_agent)

    side_e side = SENDS;  // set by the parent before this component's build phase

    stream_monitor monitor;  // always there
    uvm_sequencer #(stream_item) sequencer;  // these two in an active sender
    stream_driver driver;
    stream_taker taker;  // and this one in an active taker

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      monitor = stream_monitor::type_id::create("monitor", this);
      if (get_is_active() == UVM_PASSIVE) return;
      if (side == SENDS) begin
        sequencer = uvm_sequencer#(stream_item)::type_id::create("sequencer", this);
        driver    = stream_driver::type_id::create("driver", this);
      end else taker = stream_taker::type_id::create("taker", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if (driver != null) driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass
  // end:agent
endpackage
