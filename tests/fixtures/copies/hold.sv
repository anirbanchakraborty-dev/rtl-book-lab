module hold (
    input  logic       clk,
    input  logic       en,
    input  logic [3:0] d,
    output logic [3:0] q
);

  logic [3:0] inner;

  always_ff @(posedge clk) begin
    if (en) inner <= d;
    q <= en ? inner : ~inner;
  end

endmodule
