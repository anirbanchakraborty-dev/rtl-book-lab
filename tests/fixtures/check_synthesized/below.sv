// A register with a check of its own, for the stages that build a circuit.
module below (
    input  logic       clk,
    input  logic [3:0] d,
    output logic [3:0] q
);

  always_ff @(posedge clk) begin
    q <= d;
    assert (d != 9)
    else $error("d is nine");
  end

endmodule
