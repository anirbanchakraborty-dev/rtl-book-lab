module holds (
    input  logic            clk,
    input  logic            en,
    input  logic [1:0][3:0] d,
    output logic [1:0][3:0] q
);

  for (genvar i = 0; i < 2; i++) begin : g_copy
    if (i < 2) begin : g_kind
      hold part (
          .clk(clk),
          .en (en),
          .d  (d[i]),
          .q  (q[i])
      );
    end
  end

endmodule
