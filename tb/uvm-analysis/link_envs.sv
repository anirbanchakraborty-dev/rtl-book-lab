// Three agents on three links, and five components that listen to them.
`include "uvm_macros.svh"

package link_envs;
  import uvm_pkg::*;
  import stream_items::*;
  import stream_parts::*;
  import link_parts::*;
  import listeners::*;

  // listing:build
  class link_env extends uvm_env;
    `uvm_component_utils(link_env)

    link_agent first, middle, last;
    link_comparer fifo_check, skid_check;
    value_coverage coverage;
    pause_meter first_pauses, middle_pauses;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      uvm_config_db#(uvm_active_passive_enum)::set(this, "middle", "is_active", UVM_PASSIVE);
      first         = link_agent::type_id::create("first", this);
      middle        = link_agent::type_id::create("middle", this);
      last          = link_agent::type_id::create("last", this);
      last.side     = TAKES;
      fifo_check    = link_comparer::type_id::create("fifo_check", this);
      skid_check    = link_comparer::type_id::create("skid_check", this);
      coverage      = value_coverage::type_id::create("coverage", this);
      first_pauses  = pause_meter::type_id::create("first_pauses", this);
      middle_pauses = pause_meter::type_id::create("middle_pauses", this);
    endfunction
    // end:build

    // listing:connect
    virtual function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      first.seen.connect(fifo_check.went_in);
      first.seen.connect(first_pauses.analysis_export);

      middle.seen.connect(coverage.analysis_export);
      middle.seen.connect(middle_pauses.analysis_export);
      middle.seen.connect(fifo_check.came_out);
      middle.seen.connect(skid_check.went_in);

      last.seen.connect(skid_check.came_out);
    endfunction
    // end:connect
  endclass
endpackage
