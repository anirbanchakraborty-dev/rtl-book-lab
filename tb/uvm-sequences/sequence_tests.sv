// Four tests that differ only in the sequence they start.
`include "uvm_macros.svh"

package sequence_tests;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;
  import chain_tests::*;
  import stream_sequences::*;

  // listing:base
  virtual class sequence_test extends chain_test;
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    pure virtual function word_sequence choose();

    virtual task send_all();
      word_sequence chosen = choose();
      chosen.start(env.fifo_stage.in_agent.sequencer);
      sent = chosen.sent;
    endtask
  endclass
  // end:base

  class steady_test extends sequence_test;
    `uvm_component_utils(steady_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return counting_sequence::type_id::create("chosen");
    endfunction
  endclass

  // listing:sparse
  class sparse_test extends sequence_test;
    `uvm_component_utils(sparse_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return sparse_sequence::type_id::create("chosen");
    endfunction
  endclass
  // end:sparse

  class mixed_test extends sequence_test;
    `uvm_component_utils(mixed_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return mixed_sequence::type_id::create("chosen");
    endfunction
  endclass

  class crossing_test extends sequence_test;
    `uvm_component_utils(crossing_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function word_sequence choose();
      return crossing_sequence::type_id::create("chosen");
    endfunction
  endclass
endpackage
