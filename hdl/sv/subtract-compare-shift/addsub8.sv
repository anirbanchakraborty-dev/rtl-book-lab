module addsub8 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic       subtract,
    output logic [7:0] result,
    output logic       carry,
    output logic       overflow
);

  logic [7:0] operand;
  logic [8:0] total;

  assign operand  = subtract ? ~b : b;
  assign total    = {1'b0, a} + {1'b0, operand} + {8'd0, subtract};
  assign result   = total[7:0];
  assign carry    = total[8];
  assign overflow = (a[7] == operand[7]) && (result[7] != a[7]);

endmodule
