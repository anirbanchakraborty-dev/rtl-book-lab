`include "uvm_macros.svh"

package blind_tests;
  import uvm_pkg::*;

  class blind_test extends uvm_test;
    `uvm_component_utils(blind_test)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass
endpackage

module blind_uvm_tb;
  import uvm_pkg::*;
  import blind_tests::*;

  logic [3:0] a, y;
  increment dut (.*);
  assign a = 4'd3;

  initial run_test();
endmodule
