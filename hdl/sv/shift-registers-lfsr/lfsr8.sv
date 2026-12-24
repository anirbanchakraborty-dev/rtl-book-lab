module lfsr8 (
    input  logic       clk,
    input  logic       rst,
    output logic [7:0] q
);

  logic next_bit;

  assign next_bit = q[7] ^ q[6] ^ q[5] ^ q[0];

  always_ff @(posedge clk) begin
    if (rst) q <= 8'd1;
    else q <= {q[6:0], next_bit};
  end

endmodule
