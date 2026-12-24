module narrow (
    input  logic [7:0] x,
    output logic [3:0] low,
    output logic       fits_unsigned,
    output logic       fits_signed
);

  assign low           = x[3:0];
  assign fits_unsigned = (x[7:4] == 4'b0000);
  assign fits_signed   = (x[7:3] == 5'b00000) || (x[7:3] == 5'b11111);

endmodule
