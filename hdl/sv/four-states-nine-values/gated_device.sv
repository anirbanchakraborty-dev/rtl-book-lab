// The same device for the inside of a chip. It gives zeros unless it is asked.
module gated_device #(
    parameter logic [1:0] ADDRESS = 2'd0
) (
    input  logic       read,
    input  logic [1:0] address,
    input  logic [7:0] value,
    output logic [7:0] share
);

  // listing:body
  assign share = (read && address == ADDRESS) ? value : 8'd0;
  // end:body

endmodule
