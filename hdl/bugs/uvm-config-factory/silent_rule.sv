// Planted fault: the rule is switched off by the wrong level of the reset, so it never speaks.
// The stream link of layered-testbench, whose rule now reports through UVM.
`include "uvm_macros.svh"

interface stream_if (
    input logic clk,
    input logic rst
);
  import uvm_pkg::*;

  logic valid;
  logic ready;
  logic [7:0] data;

  clocking watch @(posedge clk);
    default input #1step;
    input valid, ready, data;
  endclocking

  // listing:rule
  held :
  assert property (@(posedge clk) disable iff (!rst) valid && !ready |=> valid && $stable(data))
  else `uvm_error("HELD", "a word was offered and then changed or taken back")
  // end:rule
endinterface
