module decode3 (
    input  logic [1:0] sel,
    output logic [2:0] y
);

  always_comb begin
    case (sel)
      2'd0: y = 3'b001;
      2'd1: y = 3'b010;
      2'd2: y = 3'b100;
      default: y = 3'b000;
    endcase
  end

endmodule
