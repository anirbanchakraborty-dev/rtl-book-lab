// The shared bus without shared lines. An OR gate for each bit joins the devices.
module selected_bus (
    input  logic        read,
    input  logic [ 1:0] address,
    input  logic [31:0] values,
    output logic [ 7:0] line
);

  // listing:body
  logic [31:0] shares;

  for (genvar i = 0; i < 4; i++) begin : g_device
    gated_device #(
        .ADDRESS(2'(i))
    ) device (
        .read,
        .address,
        .value(values[8*i+:8]),
        .share(shares[8*i+:8])
    );
  end

  assign line = shares[31:24] | shares[23:16] | shares[15:8] | shares[7:0];
  // end:body

endmodule
