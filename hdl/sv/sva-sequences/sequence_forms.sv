// Rules in ten forms, and four of them written again. A bit of failed changes at every clock edge at which
// its rule reports a failure.
module sequence_forms (
    input  logic        clk,
    input  logic        rst,
    input  logic        a,
    input  logic        b,
    output logic [13:0] failed
);

  initial failed = '0;

  // listing:right
  next_clock :
  assert property (@(posedge clk) disable iff (rst) a |=> b)
  else failed[0] <= !failed[0];

  three_later :
  assert property (@(posedge clk) disable iff (rst) a |-> ##3 b)
  else failed[1] <= !failed[1];

  within_three :
  assert property (@(posedge clk) disable iff (rst) a |=> ##[0:2] b)
  else failed[2] <= !failed[2];

  twice :
  assert property (@(posedge clk) disable iff (rst) a |=> b [* 2])
  else failed[3] <= !failed[3];

  until_b :
  assert property (@(posedge clk) disable iff (rst) $rose(a) |-> a until b)
  else failed[4] <= !failed[4];

  until_with_b :
  assert property (@(posedge clk) disable iff (rst) $rose(a) |-> a until_with b)
  else failed[5] <= !failed[5];
  // end:right

  // listing:wrong
  either :
  assert property (@(posedge clk) disable iff (rst) a |=> b or ##1 b)
  else failed[6] <= !failed[6];

  once_or_twice :
  assert property (@(posedge clk) disable iff (rst) a |=> b [* 1: 2] ##1 !b)
  else failed[7] <= !failed[7];

  throughout_b :
  assert property (@(posedge clk) disable iff (rst) $rose(a) |-> a throughout b [-> 1])
  else failed[8] <= !failed[8];

  range_first :
  assert property (@(posedge clk) disable iff (rst) a ##[1:2] b |=> a)
  else failed[9] <= !failed[9];
  // end:wrong

  // listing:again
  either_again :
  assert property (@(posedge clk) disable iff (rst) a |=> ##[0:1] b)
  else failed[10] <= !failed[10];

  once_at_least :
  assert property (@(posedge clk) disable iff (rst) a |=> b)
  else failed[11] <= !failed[11];

  twice_at_most :
  assert property (@(posedge clk) disable iff (rst) a ##1 b ##1 b |=> !b)
  else failed[11] <= !failed[11];

  throughout_again :
  assert property (@(posedge clk) disable iff (rst) $rose(a) |-> a until_with b)
  else failed[12] <= !failed[12];

  first_after_one :
  assert property (@(posedge clk) disable iff (rst) a ##1 b |=> a)
  else failed[13] <= !failed[13];

  first_after_two :
  assert property (@(posedge clk) disable iff (rst) a ##2 b |=> a)
  else failed[13] <= !failed[13];
  // end:again

endmodule
