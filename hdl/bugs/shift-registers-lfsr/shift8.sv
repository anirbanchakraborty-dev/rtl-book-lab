module shift8 (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    input  logic       sin,
    output logic [7:0] q
);

  always_ff @(posedge clk) begin
    if (rst) q <= 8'd0;
    else if (en) q <= {sin, q[7:1]};
  end

endmodule
