// The environment of the calculator with one more listener.
`include "uvm_macros.svh"

package covered_envs;
  import uvm_pkg::*;
  import calc_items::*;
  import calc_parts::*;
  import calc_envs::*;
  import calc_coverage::*;

  // listing:env
  class covered_env extends calc_env;
    `uvm_component_utils(covered_env)

    calc_cover cover_all;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      cover_all = calc_cover::type_id::create("cover_all", this);
    endfunction

    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      questions.monitor.seen.connect(cover_all.asked);
      answers.monitor.seen.connect(cover_all.answered);
    endfunction
  endclass
  // end:env

endpackage
