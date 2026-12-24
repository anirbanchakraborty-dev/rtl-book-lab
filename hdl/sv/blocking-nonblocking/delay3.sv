module delay3 (
    input  logic       clk,
    input  logic [7:0] d,
    output logic [7:0] q
);

  logic [7:0] first, second;

  always_ff @(posedge clk) begin
    first  <= d;
    second <= first;
    q      <= second;
  end

endmodule
