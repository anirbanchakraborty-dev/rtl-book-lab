module pick_sum (
    input  logic       use_b,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    output logic [7:0] y
);

  always @(a or b or c) begin
    if (use_b) y = b + c;
    else y = a + c;
  end

endmodule
