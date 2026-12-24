module invert #(
    parameter int WIDTH = 8
) (
    input  logic [WIDTH-1:0] a,
    output logic [WIDTH-1:0] y
);
  assign y = a ^ WIDTH'(8'hFF);  // bug: only the lowest eight bits change
endmodule
