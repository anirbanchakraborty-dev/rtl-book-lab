// Four agents at the inputs, a receiver at the output, two judges and the sequencer above.
`include "uvm_macros.svh"

package arbiter_envs;
  import uvm_pkg::*;
  import link_parts::*;
  import arbiter_parts::*;
  import arbiter_checks::*;

  // listing:env
  class arbiter_env extends uvm_env;
    `uvm_component_utils(arbiter_env)

    link_agent from[INPUTS];
    tagged_receiver receiver;
    arbiter_board board;
    turn_watch turns;
    arbiter_sequencer sequencer;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      foreach (from[i]) from[i] = link_agent::type_id::create($sformatf("from%0d", i), this);
      receiver  = tagged_receiver::type_id::create("receiver", this);
      board     = arbiter_board::type_id::create("board", this);
      turns     = turn_watch::type_id::create("turns", this);
      sequencer = arbiter_sequencer::type_id::create("sequencer", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      foreach (from[i]) begin
        from[i].seen.connect(board.sent[i].analysis_export);
        sequencer.inputs[i] = from[i].sequencer;
      end
      receiver.seen.connect(board.came);
    endfunction
  endclass
  // end:env
endpackage
