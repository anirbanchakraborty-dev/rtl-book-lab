module sum3 (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    output logic [9:0] sum
);

  logic [9:0] total;

  always_comb begin
    total = {2'b00, a};
    total = total + {2'b00, b};
    total = total + {2'b00, c};
  end

  always_ff @(posedge clk) sum <= total;

endmodule
