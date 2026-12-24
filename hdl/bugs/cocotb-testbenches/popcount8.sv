module popcount8 (
    input  logic [7:0] x,
    output logic [3:0] count
);

  logic [2:0] total;  // one bit too few to hold 8

  always_comb begin
    total = 3'd0;
    for (int i = 0; i < 8; i++) begin
      total = total + {2'd0, x[i]};
    end
  end

  assign count = {1'b0, total};

endmodule
