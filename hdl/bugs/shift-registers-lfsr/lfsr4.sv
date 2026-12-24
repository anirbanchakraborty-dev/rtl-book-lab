module lfsr4 (
    input  logic       clk,
    input  logic       rst,
    output logic [3:0] q
);

  logic next_bit;

  assign next_bit = q[3] ^ q[2];

  always_ff @(posedge clk) begin
    if (rst) q <= 4'd0;
    else q <= {q[2:0], next_bit};
  end

endmodule
