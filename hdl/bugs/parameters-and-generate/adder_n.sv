module adder_n #(
    parameter int WIDTH = 8
) (
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    input  logic             cin,
    output logic [WIDTH-1:0] sum,
    output logic             cout
);

  logic [WIDTH:0] carry;

  assign carry[0] = cin;

  for (genvar i = 0; i < WIDTH; i++) begin : g_bit
    full_adder add (
        .a   (a[i]),
        .b   (b[i]),
        .cin (carry[0]),  // fault: every bit is given the first carry
        .sum (sum[i]),
        .cout(carry[i+1])
    );
  end

  assign cout = carry[WIDTH];

endmodule
