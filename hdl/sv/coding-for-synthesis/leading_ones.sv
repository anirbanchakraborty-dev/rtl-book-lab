module leading_ones (
    input  logic [7:0] data,
    output logic [3:0] ones
);

  // listing:loop
  logic counting;

  always_comb begin
    ones     = 4'd0;
    counting = 1'b1;
    for (int i = 7; i >= 0; i--) begin
      if (!data[i]) counting = 1'b0;
      if (counting) ones = ones + 4'd1;
    end
  end
  // end:loop

endmodule
