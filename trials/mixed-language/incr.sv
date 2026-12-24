// The combinational part, in SystemVerilog: add one.
module incr (
    input  logic [3:0] a,
    output logic [3:0] y
);
  assign y = a + 4'd1;
endmodule
