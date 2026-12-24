module decode8 (
    input  logic [2:0] a,
    output logic [7:0] y
);

  always_comb begin
    y    = 8'd0;
    y[a] = 1'b1;
  end

endmodule
