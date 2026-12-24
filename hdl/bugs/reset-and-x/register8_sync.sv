module register8_sync (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    input  logic [7:0] d,
    output logic [7:0] q
);

  always_ff @(posedge clk) begin
    if (en) q <= d;
    else if (rst) q <= 8'd0;
  end

endmodule
