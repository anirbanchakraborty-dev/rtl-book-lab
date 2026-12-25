// Five rules about serial_ones, each written over several clocks.
module ones_rules (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic       in_ready,
    input logic [7:0] in_data,
    input logic       out_valid,
    input logic       out_ready,
    input logic [3:0] out_data
);

`ifndef SYNTHESIS
  // listing:offer
  offer_stands :
  assert property (@(posedge clk) disable iff (rst) out_valid && !out_ready |=> out_valid)
  else $error("the offer was withdrawn");

  result_stands :
  assert property (@(posedge clk) disable iff (rst) out_valid && !out_ready |=> $stable(out_data))
  else $error("the result changed while it waited");
  // end:offer

  // listing:time
  takes_eight :
  assert property (@(posedge clk) disable iff (rst)
      in_valid && in_ready |=> !out_valid [* 8] ##1 out_valid)
  else $error("the result did not come after eight clocks");
  // end:time

  // listing:closed
  closed_while_busy :
  assert property (@(posedge clk) disable iff (rst)
      in_valid && in_ready |=> !in_ready until_with out_valid)
  else $error("ready came back too soon");
  // end:closed

  // verilog_format: off
  // listing:count
  property counts_ones;
    logic [7:0] word;
    @(posedge clk) disable iff (rst)
      (in_valid && in_ready, word = in_data) |-> ##9 out_data == 4'($countones(word));
  endproperty

  right_count :
  assert property (counts_ones)
  else $error("the result is not the number of ones");
  // end:count
  // verilog_format: on
`endif

endmodule
