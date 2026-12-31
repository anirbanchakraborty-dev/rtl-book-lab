// Planted bug: the bursts are asked to be longer than burst_sequence allows.
`include "uvm_macros.svh"

package stream_sequences;
  import uvm_pkg::*;
  import stream_items::*;

  // listing:base
  // What all sequences here have in common: they know how many words they sent.
  virtual class word_sequence extends uvm_sequence #(stream_item);
    int sent = 0;

    function new(string name = "word_sequence");
      super.new(name);
    endfunction

    // Runs another sequence on the same sequencer and adds its words.
    virtual task run_child(word_sequence child);
      child.start(m_sequencer, this);
      sent += child.sent;
    endtask
  endclass
  // end:base

  // listing:counting
  // Consecutive values without idle cycles.
  class counting_sequence extends word_sequence;
    `uvm_object_utils(counting_sequence)

    int first = 0;
    int words = 256;

    function new(string name = "counting_sequence");
      super.new(name);
    endfunction

    virtual task body();
      for (int i = 0; i < words; i++) begin
        stream_item item = stream_item::type_id::create("item");
        start_item(item);
        item.data = 8'(first + i);
        item.gap  = 0;
        finish_item(item);
        sent++;
      end
    endtask
  endclass
  // end:counting

  // listing:sparse
  // Random words with the gaps that stream_item allows.
  class sparse_sequence extends word_sequence;
    `uvm_object_utils(sparse_sequence)

    int words = 300;

    function new(string name = "sparse_sequence");
      super.new(name);
    endfunction

    virtual task body();
      repeat (words) begin
        stream_item item = stream_item::type_id::create("item");
        start_item(item);
        if (!item.randomize()) `uvm_error("RANDOM", "no word fits the constraints")
        finish_item(item);
        sent++;
      end
    endtask
  endclass
  // end:sparse

  // listing:burst
  // A pause, and then a number of words without idle cycles.
  class burst_sequence extends word_sequence;
    `uvm_object_utils(burst_sequence)

    rand int unsigned pause;
    rand int unsigned words;

    constraint shape {
      pause <= 40;
      words inside {[1 : 20]};
    }

    function new(string name = "burst_sequence");
      super.new(name);
    endfunction

    virtual task body();
      for (int i = 0; i < words; i++) begin
        stream_item item = stream_item::type_id::create("item");
        start_item(item);
        if (!item.randomize()) `uvm_error("RANDOM", "no word fits the constraints")
        item.gap = (i == 0) ? pause : 0;
        finish_item(item);
        sent++;
      end
    endtask
  endclass
  // end:burst

  // listing:mixed
  // Long bursts, then random words, then consecutive values.
  class mixed_sequence extends word_sequence;
    `uvm_object_utils(mixed_sequence)

    function new(string name = "mixed_sequence");
      super.new(name);
    endfunction

    virtual task body();
      sparse_sequence sparse;
      counting_sequence counting;
      repeat (20) begin
        burst_sequence burst = burst_sequence::type_id::create("burst");
        if (!burst.randomize() with {words >= 24;}) `uvm_error("RANDOM", "no burst fits the constraints")
        run_child(burst);
      end
      sparse = sparse_sequence::type_id::create("sparse");
      sparse.words = 50;
      run_child(sparse);
      counting = counting_sequence::type_id::create("counting");
      counting.words = 64;
      run_child(counting);
    endtask
  endclass
  // end:mixed

  // listing:crossing
  // Two sequences at the same time on one sequencer.
  class crossing_sequence extends word_sequence;
    `uvm_object_utils(crossing_sequence)

    function new(string name = "crossing_sequence");
      super.new(name);
    endfunction

    virtual task body();
      counting_sequence low = counting_sequence::type_id::create("low");
      counting_sequence high = counting_sequence::type_id::create("high");
      low.words  = 16;
      high.first = 'h80;
      high.words = 16;
      fork
        run_child(low);
        run_child(high);
      join
    endtask
  endclass
  // end:crossing
endpackage
