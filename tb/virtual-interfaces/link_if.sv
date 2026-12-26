// One link of a stream, with the clock and a clocking block that observes it.
interface link_if (
    input logic clk
);
  // listing:link
  logic valid;
  logic ready;
  logic [7:0] data;

  clocking watch @(posedge clk);
    default input #1step;
    input valid, ready, data;
  endclocking
  // end:link
endinterface
