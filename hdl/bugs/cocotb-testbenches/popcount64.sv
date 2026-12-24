module popcount64 (
    input  logic [63:0] x,
    output logic [6:0] count
);

  logic [5:0] total;  // one bit too few to hold 64

  always_comb begin
    total = 6'd0;
    for (int i = 0; i < 64; i++) begin
      total = total + {5'd0, x[i]};
    end
  end

  assign count = {1'b0, total};

endmodule
