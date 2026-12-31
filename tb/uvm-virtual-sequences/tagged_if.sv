// The output link of the arbiter: a stream whose words carry the number of their input.
interface tagged_if (
    input logic clk,
    input logic rst
);
  logic valid;
  logic ready;
  logic [7:0] data;
  logic [1:0] source;

  clocking watch @(posedge clk);
    default input #1step;
    input valid, ready, data, source;
  endclocking

  held :
  assert property (@(posedge clk) disable iff (rst)
      valid && !ready |=> valid && $stable(data) && $stable(source))
  else $error("a word was offered and then changed or taken back");
endinterface
