module sum3 (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    output logic [9:0] sum
);

  logic [9:0] total;

  always_ff @(posedge clk) begin
    total <= {2'b00, a} + {2'b00, b};
    sum   <= total + {2'b00, c};
  end

endmodule
