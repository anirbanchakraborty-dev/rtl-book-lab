// What has been tried on the calculator: which operands met, and how many sums overtook a product.
`include "uvm_macros.svh"

package calc_coverage;
  import uvm_pkg::*;
  import calc_items::*;

  `uvm_analysis_imp_decl(_asked)
  `uvm_analysis_imp_decl(_answered)

  // listing:groups
  class calc_cover extends uvm_component;
    `uvm_component_utils(calc_cover)

    covergroup operands with function sample (bit times, logic [7:0] a, logic [7:0] b);
      option.per_instance = 1;
      kind: coverpoint times {bins sum = {0}; bins product = {1};}
      first: coverpoint a {bins zero = {0}; bins middle = {[1 : 254]}; bins top = {255};}
      second: coverpoint b {bins zero = {0}; bins middle = {[1 : 254]}; bins top = {255};}
      trio: cross kind, first, second;
    endgroup

    covergroup passing with function sample (logic [3:0] sums);
      option.per_instance = 1;
      overtakes: coverpoint sums {bins count[] = {[0 : 8]}; illegal_bins too_many = {[9 : 15]};}
    endgroup
    // end:groups

    // listing:ports
    uvm_analysis_imp_asked #(question, calc_cover) asked;
    uvm_analysis_imp_answered #(answer, calc_cover) answered;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      operands = new();
      passing  = new();
      asked    = new("asked", this);
      answered = new("answered", this);
    endfunction
    // end:ports

    // listing:sampling
    bit waiting;  // a product was asked for and not yet answered
    logic [3:0] waiting_tag;
    logic [3:0] overtaken;

    virtual function void write_asked(question item);
      operands.sample(item.times, item.a, item.b);
      if (item.times) begin
        waiting     = 1;
        waiting_tag = item.tag;
        overtaken   = 0;
      end
    endfunction

    virtual function void write_answered(answer item);
      if (!waiting) return;
      if (item.tag == waiting_tag) begin
        passing.sample(overtaken);
        waiting = 0;
      end else overtaken++;
    endfunction
    // end:sampling

    // listing:reading
    virtual function real of_operands();
      return operands.trio.get_inst_coverage();
    endfunction

    virtual function real of_overtakes();
      return passing.overtakes.get_inst_coverage();
    endfunction

    virtual function bit complete();
      return of_operands() == 100.0 && of_overtakes() == 100.0;
    endfunction
    // end:reading
  endclass

endpackage
