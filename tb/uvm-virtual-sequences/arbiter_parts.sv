// The parts at the output of the arbiter, and the sequencer that knows all inputs.
`include "uvm_macros.svh"

package arbiter_parts;
  import uvm_pkg::*;
  import stream_items::*;

  parameter int INPUTS = 4;

  // listing:sequencer
  class arbiter_sequencer extends uvm_sequencer;
    `uvm_component_utils(arbiter_sequencer)

    uvm_sequencer #(stream_item) inputs[INPUTS];  // set by the environment

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass
  // end:sequencer

  // A word at the output, with the number of the input it came from.
  class tagged_item extends uvm_sequence_item;
    `uvm_object_utils(tagged_item)

    logic [7:0] data;
    logic [1:0] source;

    function new(string name = "tagged_item");
      super.new(name);
    endfunction
  endclass

  // Accepts a word in two of three cycles, and reports every word that passes.
  class tagged_receiver extends uvm_component;
    `uvm_component_utils(tagged_receiver)

    virtual tagged_if wires;
    uvm_analysis_port #(tagged_item) seen;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      seen = new("seen", this);
      if (!uvm_config_db#(virtual tagged_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        wires.ready <= $urandom_range(1, 3) != 1;
        if (!wires.rst && wires.watch.valid && wires.watch.ready) begin
          tagged_item item = tagged_item::type_id::create("item");
          item.data   = wires.watch.data;
          item.source = wires.watch.source;
          seen.write(item);
        end
      end
    endtask
  endclass
endpackage
