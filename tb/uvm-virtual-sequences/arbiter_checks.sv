// Two judges: one for the words, one for the turns.
`include "uvm_macros.svh"

package arbiter_checks;
  import uvm_pkg::*;
  import stream_items::*;
  import arbiter_parts::*;

  // listing:board
  // The words of each input have to come out in their order, with the number of the input.
  class arbiter_board extends uvm_component;
    `uvm_component_utils(arbiter_board)

    uvm_tlm_analysis_fifo #(stream_item) sent[INPUTS];
    uvm_analysis_imp #(tagged_item, arbiter_board) came;
    int delivered = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      came = new("came", this);
      foreach (sent[i]) sent[i] = new($sformatf("sent%0d", i), this);
    endfunction

    virtual function void write(tagged_item item);
      stream_item expected;
      delivered++;
      if (!sent[item.source].try_get(expected))
        `uvm_error("NONE", $sformatf("%h came from input %0d, which owes nothing", item.data,
                                     item.source))
      else if (item.data !== expected.data)
        `uvm_error("WORD", $sformatf("input %0d sent %h, and %h came out", item.source,
                                     expected.data, item.data))
    endfunction

    virtual function void check_phase(uvm_phase phase);
      super.check_phase(phase);
      foreach (sent[i])
      if (sent[i].used() != 0)
        `uvm_error("LEFT", $sformatf("%0d words of input %0d never came out", sent[i].used(), i))
    endfunction
  endclass
  // end:board

  // listing:turns
  // No input may wait while more than three words of the others are accepted.
  class turn_watch extends uvm_component;
    `uvm_component_utils(turn_watch)

    virtual turns_if wires;
    int overtaken[INPUTS];  // words of the others since this input began to wait
    int longest = 0;
    int together = 0;  // cycles in which all inputs asked

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual turns_if)::get(this, "", "wires", wires))
        `uvm_fatal("WIRES", "no interface was set for this component")
    endfunction

    virtual task run_phase(uvm_phase phase);
      forever begin
        @(wires.watch);
        if (!wires.rst) look(wires.watch.valid, wires.watch.ready);
      end
    endtask

    virtual function void look(logic [INPUTS-1:0] valid, logic [INPUTS-1:0] ready);
      if (valid == '1) together++;
      foreach (overtaken[i]) begin
        if (!valid[i] || ready[i]) overtaken[i] = 0;
        else if ((valid & ready) != 0) overtaken[i]++;
        if (overtaken[i] > longest) longest = overtaken[i];
        if (overtaken[i] == INPUTS)
          `uvm_error("TURN", $sformatf("input %0d still waits after %0d words of the others", i,
                                       INPUTS))
      end
    endfunction

    virtual function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("TURNS", $sformatf("all asked in %0d cycles, at most %0d words went first",
                                   together, longest), UVM_LOW)
    endfunction
  endclass
  // end:turns
endpackage
