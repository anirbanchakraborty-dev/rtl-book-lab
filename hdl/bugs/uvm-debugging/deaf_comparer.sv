// Bug: the comparer notes a wrong word at a verbosity that nobody switches on.
// Three components that listen to monitors.
`include "uvm_macros.svh"

package listeners;
  import uvm_pkg::*;
  import stream_items::*;

  // listing:pauses
  // The longest time between two words on a link.
  class pause_meter extends uvm_subscriber #(stream_item);
    `uvm_component_utils(pause_meter)

    int words = 0;
    realtime last, longest = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void write(stream_item t);
      if (words > 0 && $realtime - last > longest) longest = $realtime - last;
      last = $realtime;
      words++;
    endfunction

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("PAUSE", $sformatf("%0d words, at most %0t apart", words, longest), UVM_LOW)
    endfunction
  endclass
  // end:pauses

  // listing:values
  // Which values have passed, in 16 ranges of 16.
  class value_coverage extends uvm_subscriber #(stream_item);
    `uvm_component_utils(value_coverage)

    int words = 0;

    covergroup values with function sample (logic [7:0] data);
      option.per_instance = 1;
      range: coverpoint data {bins sixteenth[16] = {[0 : 255]};}
      edges: coverpoint data {bins zero = {0}; bins largest = {255};}
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      values = new;
    endfunction

    virtual function void write(stream_item t);
      values.sample(t.data);
      words++;
    endfunction

    virtual function void check_phase(uvm_phase phase);
      if (words == 0) `uvm_error("SILENT", "the coverage collector heard no word")
    endfunction

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("COVER", $sformatf("ranges %0.1f %%, edges %0.1f %%", values.range.get_inst_coverage(),
                                   values.edges.get_inst_coverage()), UVM_LOW)
    endfunction
  endclass
  // end:values

  // listing:comparer
  `uvm_analysis_imp_decl(_in)
  `uvm_analysis_imp_decl(_out)

  // Every word that went into a block has to come out, in the same order.
  class link_comparer extends uvm_component;
    `uvm_component_utils(link_comparer)

    uvm_analysis_imp_in #(stream_item, link_comparer) went_in;
    uvm_analysis_imp_out #(stream_item, link_comparer) came_out;

    stream_item inside_now[$];
    int compared = 0;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      went_in  = new("went_in", this);
      came_out = new("came_out", this);
    endfunction

    virtual function void write_in(stream_item t);
      inside_now.push_back(t);
    endfunction

    virtual function void write_out(stream_item t);
      stream_item expected;
      compared++;
      if (inside_now.size() == 0) begin
        `uvm_error("EXTRA", "a word came out of an empty stage")
        return;
      end
      expected = inside_now.pop_front();
      if (!t.compare(expected))
        `uvm_info("WORD", $sformatf("%h came out, expected %h", t.data, expected.data), UVM_DEBUG)
    endfunction
    // end:comparer

    virtual function void check_phase(uvm_phase phase);
      if (compared == 0) `uvm_error("EMPTY", "no word was compared")
      if (inside_now.size() != 0)
        `uvm_error("INSIDE", $sformatf("%0d words went in and never came out", inside_now.size()))
    endfunction

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("DONE", $sformatf("%0d words compared", compared), UVM_LOW)
    endfunction
  endclass
endpackage
