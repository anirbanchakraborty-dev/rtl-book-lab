`include "uvm_macros.svh"

package increment_tests;
  import uvm_pkg::*;

  virtual class increment_test extends uvm_test;
    virtual increment_if pins;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      if (!uvm_config_db#(virtual increment_if)::get(this, "", "pins", pins))
        `uvm_fatal("PINS", "no pins")
    endfunction

    task try_values(int first, int last);
      for (int i = first; i <= last; i++) begin
        pins.a = 4'(i);
        #1 if (pins.y != 4'(i + 1)) `uvm_error("SUM", $sformatf("%0d gave %0d", pins.a, pins.y))
      end
    endtask
  endclass

  class low_test extends increment_test;
    `uvm_component_utils(low_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      try_values(0, 7);
      phase.drop_objection(this);
    endtask
  endclass

  class high_test extends increment_test;
    `uvm_component_utils(high_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      try_values(8, 15);
      phase.drop_objection(this);
    endtask
  endclass
endpackage

interface increment_if;
  logic [3:0] a, y;
endinterface

module increment_uvm_tb;
  import uvm_pkg::*;
  import increment_tests::*;

  increment_if pins ();
  increment dut (
      .a(pins.a),
      .y(pins.y)
  );

  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("increment_uvm_tb.vcd");
      $dumpvars;
    end
    uvm_config_db#(virtual increment_if)::set(null, "*", "pins", pins);
    run_test();
  end
endmodule
