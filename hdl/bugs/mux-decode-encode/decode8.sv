module decode8 (
    input  logic [2:0] a,
    output logic [7:0] y
);

  always_comb begin
    y    = 8'd1;  // line 0 should start at 0 like the others
    y[a] = 1'b1;
  end

endmodule
