// The environment: two agents, the model, and the scoreboard that the test asks for.
`include "uvm_macros.svh"

package calc_envs;
  import uvm_pkg::*;
  import calc_parts::*;
  import calc_checks::*;

  // listing:env
  class calc_env extends uvm_env;
    `uvm_component_utils(calc_env)

    bit in_line = 0;  // the answers keep the order of the questions

    question_agent questions;
    answer_agent answers;
    calc_predictor model;
    line_scoreboard by_line;
    label_scoreboard by_label;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      questions = question_agent::type_id::create("questions", this);
      answers   = answer_agent::type_id::create("answers", this);
      model     = calc_predictor::type_id::create("model", this);
      if (in_line) by_line = line_scoreboard::type_id::create("by_line", this);
      else by_label = label_scoreboard::type_id::create("by_label", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      questions.monitor.seen.connect(model.analysis_export);
      if (in_line) begin
        model.expected.connect(by_line.expected.analysis_export);
        answers.monitor.seen.connect(by_line.actual.analysis_export);
      end else begin
        model.expected.connect(by_label.expected);
        answers.monitor.seen.connect(by_label.actual);
      end
    endfunction

    virtual function int compared();
      return in_line ? by_line.compared : by_label.compared;
    endfunction
  endclass
  // end:env
endpackage
