// A pass-through whose own check fires while the test looks only at the output.
module limit (
    input  logic       clk,
    input  logic [3:0] a,
    output logic [3:0] y
);
  assign y = a;

  always_ff @(posedge clk) begin
    assert (a != 4'd9)
    else $error("a is nine");
  end
endmodule
