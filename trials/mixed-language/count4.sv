// The register, in SystemVerilog, using the VHDL adder.
module count4 (
    input  logic       clk,
    input  logic       rst,
    output logic [3:0] q
);
  logic [3:0] next;

  incr u_incr (
      .a(q),
      .y(next)
  );

  always_ff @(posedge clk) begin
    if (rst) q <= 4'd0;
    else q <= next;
  end
endmodule
