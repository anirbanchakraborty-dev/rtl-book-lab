// The two links of the calculator, what a monitor sees of them, and the rule for both senders.
interface calc_if (
    input logic clk,
    input logic rst
);
  logic in_valid, in_ready, in_times;
  logic [3:0] in_label;
  logic [7:0] in_a, in_b;
  logic out_valid, out_ready;
  logic [ 3:0] out_label;
  logic [15:0] out_value;

  clocking watch @(posedge clk);
    default input #1step;
    input in_valid, in_ready, in_times, in_label, in_a, in_b;
    input out_valid, out_ready, out_label, out_value;
  endclocking

  // listing:held
  question_held :
  assert property (@(posedge clk) disable iff (rst) in_valid && !in_ready |=>
      in_valid && $stable({in_label, in_times, in_a, in_b}))
  else $error("a question was offered and then changed or taken back");

  answer_held :
  assert property (@(posedge clk) disable iff (rst) out_valid && !out_ready |=>
      out_valid && $stable({out_label, out_value}))
  else $error("an answer was offered and then changed or taken back");
  // end:held
endinterface
