// One device on the shared lines. It lets go of them unless it is asked.
module bus_device #(
    parameter logic [1:0] ADDRESS = 2'd0
) (
    input  logic       read,
    input  logic [1:0] address,
    input  logic [7:0] value,
    output wire  [7:0] line
);

  // listing:body
  assign line = (read && address == ADDRESS) ? value : 8'bzzzzzzzz;
  // end:body

endmodule
