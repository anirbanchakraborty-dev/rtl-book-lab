module leading_ones (
    input  logic [7:0] data,
    output logic [3:0] ones
);

  always_comb begin
    ones = 4'd0;
    for (int i = 7; i >= 0; i--) begin
      if (data[i]) ones = ones + 4'd1;
    end
  end

endmodule
