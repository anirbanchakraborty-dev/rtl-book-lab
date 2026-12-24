module compare8 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic       is_signed,
    output logic       equal,
    output logic       less
);

  logic [7:0] difference;

  assign difference = a - b;
  assign equal = a == b;

  always_comb begin
    if (is_signed) less = difference[7];
    else           less = a < b;
  end

endmodule
