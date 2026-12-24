module popcount64 (
    input  logic [63:0] x,
    output logic [6:0] count
);

  always_comb begin
    count = 7'd0;
    for (int i = 0; i < 64; i++) begin
      count = count + {6'd0, x[i]};
    end
  end

endmodule
