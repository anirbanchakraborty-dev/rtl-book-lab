// Three devices on one line with a pull-up resistor. Any of them can hold it at 0.
module wait_line (
    input  logic [2:0] hold,
    output tri1        line,
    output logic       waiting
);

  // listing:body
  for (genvar i = 0; i < 3; i++) begin : g_device
    assign line = hold[i] ? 1'b0 : 1'bz;
  end

  assign waiting = !line;
  // end:body

endmodule
