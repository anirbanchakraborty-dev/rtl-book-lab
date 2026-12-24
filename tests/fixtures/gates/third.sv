module third (
    input  logic [1:0] sel,
    output logic       y
);
  always_comb begin
    y = 1'b0;
    case (sel)
      2'd0: y = 1'b0;
      2'd1: y = 1'b0;
      2'd2: y = 1'b1;
      default: y = 1'b0;
    endcase
  end
endmodule
