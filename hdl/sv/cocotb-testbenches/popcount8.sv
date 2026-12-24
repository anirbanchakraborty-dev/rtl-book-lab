module popcount8 (
    input  logic [7:0] x,
    output logic [3:0] count
);

  always_comb begin
    count = 4'd0;
    for (int i = 0; i < 8; i++) begin
      count = count + {3'd0, x[i]};
    end
  end

endmodule
