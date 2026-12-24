module encode8 (
    input  logic [7:0] req,
    output logic [2:0] code,
    output logic       valid
);

  always_comb begin
    code  = 3'd0;
    valid = 1'b0;
    // counting down lets the lowest line win
    for (int i = 7; i >= 0; i--) begin
      if (req[i]) begin
        code  = 3'(i);
        valid = 1'b1;
      end
    end
  end

endmodule
