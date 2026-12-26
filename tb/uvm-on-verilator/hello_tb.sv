// The smallest UVM program: one test, one message, no design.
// listing:hello
`include "uvm_macros.svh"

module hello_tb;
  import uvm_pkg::*;

  class hello_test extends uvm_test;
    `uvm_component_utils(hello_test)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      #100 `uvm_info("HELLO", "UVM runs on this machine", UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass

  initial run_test();
endmodule
// end:hello
