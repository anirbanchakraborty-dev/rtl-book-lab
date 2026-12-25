module increment (
    input  logic [3:0] a,
    output logic [3:0] y
);
  assign y = a + 4'd2;
endmodule
