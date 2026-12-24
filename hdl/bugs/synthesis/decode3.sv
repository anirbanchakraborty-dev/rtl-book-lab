module decode3 (
    input  logic [1:0] sel,
    output logic [2:0] y
);

  always_comb begin
    y = 3'b000;
    (* full_case *)
    case (sel)
      2'd0: y = 3'b001;
      2'd1: y = 3'b010;
      2'd2: y = 3'b100;
    endcase
  end

endmodule
