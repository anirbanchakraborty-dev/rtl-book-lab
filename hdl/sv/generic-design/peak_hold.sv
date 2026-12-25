// Keeps the largest value since the reset. The type decides how two values are compared.
module peak_hold #(
    parameter type value_t = logic [7:0]
) (
    input  logic   clk,
    input  logic   rst,
    input  logic   valid,
    input  value_t value,
    output logic   seen,
    output value_t peak
);

  // listing:body
  always_ff @(posedge clk) begin
    if (rst) begin
      seen <= 1'b0;
    end else if (valid) begin
      seen <= 1'b1;
    end
    if (valid && (!seen || peak < value)) begin
      peak <= value;
    end
  end
  // end:body

endmodule
