// A stream link with the clock, a clocking block that observes it, and the rule for its sender.
interface stream_if (
    input logic clk,
    input logic rst
);
  // listing:stream
  logic valid;
  logic ready;
  logic [7:0] data;

  clocking watch @(posedge clk);
    default input #1step;
    input valid, ready, data;
  endclocking

  held :
  assert property (@(posedge clk) disable iff (rst) valid && !ready |=> valid && $stable(data))
  else $error("a word was offered and then changed or taken back");
  // end:stream
endinterface
