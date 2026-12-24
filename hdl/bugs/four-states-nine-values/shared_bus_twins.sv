// Bug: the last device has been given the address of the one before it.
module shared_bus (
    input  logic        read,
    input  logic [ 1:0] address,
    input  logic [31:0] values,
    output wire  [ 7:0] line
);

  // listing:body
  for (genvar i = 0; i < 4; i++) begin : g_device
    bus_device #(
        .ADDRESS(i == 3 ? 2'd2 : 2'(i))
    ) device (
        .read,
        .address,
        .value(values[8*i+:8]),
        .line
    );
  end
  // end:body

endmodule
