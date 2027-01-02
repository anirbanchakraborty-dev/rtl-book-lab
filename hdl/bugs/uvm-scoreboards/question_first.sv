// Planted fault: an answer that is reported before its question counts as an error.
// The model that predicts an answer, and two scoreboards that compare.
`include "uvm_macros.svh"

package calc_checks;
  import uvm_pkg::*;
  import calc_items::*;

  `uvm_analysis_imp_decl(_expected)
  `uvm_analysis_imp_decl(_actual)

  // listing:predictor
  class calc_predictor extends uvm_subscriber #(question);
    `uvm_component_utils(calc_predictor)

    uvm_analysis_port #(answer) expected;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      expected = new("expected", this);
    endfunction

    virtual function void write(question t);
      answer item = answer::type_id::create("item");
      item.tag = t.tag;
      if (t.times) item.value = 16'(t.a) * 16'(t.b);
      else item.value = 16'(t.a) + 16'(t.b);
      expected.write(item);
    endfunction
  endclass
  // end:predictor

  // listing:line
  // Compares in the order of the questions.
  class line_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(line_scoreboard)

    uvm_tlm_analysis_fifo #(answer) expected;
    uvm_tlm_analysis_fifo #(answer) actual;
    int compared = 0;
    answer due = null;  // taken out of its queue and not yet compared

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      expected = new("expected", this);
      actual   = new("actual", this);
    endfunction

    virtual task run_phase(uvm_phase phase);
      answer came;
      forever begin
        expected.get(due);
        actual.get(came);
        if (came.tag !== due.tag || came.value !== due.value)
          `uvm_error("ANSWER", {"expected ", due.convert2string(), ", but got ", came.convert2string()})
        due = null;
        compared++;
      end
    endtask

    virtual function void check_phase(uvm_phase phase);
      if (due != null) `uvm_error("MISSING", {"no answer came for ", due.convert2string()})
      if (expected.used() != 0)
        `uvm_error("MISSING", $sformatf("%0d further answers never came", expected.used()))
      if (actual.used() != 0)
        `uvm_error("UNASKED", $sformatf("%0d answers too many", actual.used()))
    endfunction

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("DONE", $sformatf("%0d answers compared in line", compared), UVM_LOW)
    endfunction
  endclass
  // end:line

  // listing:store
  // Finds the expected answer by its label, in whatever order the answers come.
  class label_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(label_scoreboard)

    uvm_analysis_imp_expected #(answer, label_scoreboard) expected;
    uvm_analysis_imp_actual #(answer, label_scoreboard) actual;

    answer due[bit [3:0]];  // expected answers that have not come yet
    bit [3:0] line[$];  // their labels, the oldest question first
    answer early = null;  // an answer whose question is not known yet
    realtime early_at;

    int compared = 0;
    int overtook = 0;
    int came_first = 0;
    // end:store

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      expected = new("expected", this);
      actual   = new("actual", this);
    endfunction

    // listing:writes
    virtual function void write_expected(answer t);
      look_back();
      if (due.exists(t.tag))
        `uvm_error("REUSED", $sformatf("label %0d was given out twice", t.tag))
      if (early != null && early.tag == t.tag) begin
        if (line.size() != 0) overtook++;
        compare_answers(t, early);
        early = null;
      end else begin
        due[t.tag] = t;
        line.push_back(t.tag);
      end
    endfunction

    virtual function void write_actual(answer t);
      look_back();
      if (due.exists(t.tag)) begin
        if (line[0] != t.tag) overtook++;
        compare_answers(due[t.tag], t);
        due.delete(t.tag);
        foreach (line[i])
        if (line[i] == t.tag) begin
          line.delete(i);
          break;
        end
      end else begin
        `uvm_error("UNASKED", {"nobody asked for ", t.convert2string()})
      end
    endfunction
    // end:writes

    // listing:look_back
    // An answer may be reported before its question only within one moment of time.
    function void look_back();
      if (early != null && early_at != $realtime) begin
        `uvm_error("UNASKED", {"nobody asked for ", early.convert2string()})
        early = null;
      end
    endfunction
    // end:look_back

    function void compare_answers(answer wanted, answer came);
      if (came.value !== wanted.value)
        `uvm_error("ANSWER", {"expected ", wanted.convert2string(), ", but got ", came.convert2string()})
      compared++;
    endfunction

    // listing:ending
    virtual function void check_phase(uvm_phase phase);
      if (early != null) `uvm_error("UNASKED", {"nobody asked for ", early.convert2string()})
      foreach (due[i]) `uvm_error("MISSING", {"no answer came for ", due[i].convert2string()})
      if (compared == 0) `uvm_error("SILENT", "no answer was compared")
    endfunction
    // end:ending

    virtual function void report_phase(uvm_phase phase);
      `uvm_info("DONE", $sformatf("%0d answers compared by label", compared), UVM_LOW)
      `uvm_info("ORDER", $sformatf(
                "%0d overtook an older question, %0d were reported before their own", overtook,
                came_first), UVM_LOW)
    endfunction
  endclass
endpackage
