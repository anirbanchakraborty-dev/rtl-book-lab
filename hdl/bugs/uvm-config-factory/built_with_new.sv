// Planted fault: the agent builds its driver without the factory.
// The agent of stream_parts with a monitor that announces each word to whoever listens.
`include "uvm_macros.svh"

package link_parts;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;

  // listing:monitor
  class link_monitor extends uvm_monitor;
    `uvm_component_utils(link_monitor)

    virtual stream_if wires;
    uvm_analysis_port #(stream_item) seen;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new("seen", this);
      if (!uvm_config_db#(virtual stream_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        if (!wires.rst && wires.watch.valid && wires.watch.ready) begin
          stream_item item = stream_item::type_id::create("item");
          item.data = wires.watch.data;
          seen.write(item);
        end
      end
    endtask
  endclass
  // end:monitor

  // listing:agent
  class link_agent extends uvm_agent;
    `uvm_component_utils(link_agent)

    side_e side = SENDS;  // set by the parent before this component's build phase

    uvm_analysis_port #(stream_item) seen;  // the monitor's announcements, for the outside

    link_monitor monitor;
    uvm_sequencer #(stream_item) sequencer;
    stream_driver driver;
    stream_taker taker;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen    = new("seen", this);
      monitor = link_monitor::type_id::create("monitor", this);
      if (get_is_active() == UVM_PASSIVE) return;
      if (side == SENDS) begin
        sequencer = uvm_sequencer#(stream_item)::type_id::create("sequencer", this);
        driver    = new("driver", this);
      end else taker = stream_taker::type_id::create("taker", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      monitor.seen.connect(seen);
      if (driver != null) driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass
  // end:agent
endpackage
