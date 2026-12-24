module adder_out #(
    parameter int WIDTH      = 8,
    parameter bit OUTPUT_REG = 1
) (
    input  logic             clk,
    input  logic [WIDTH-1:0] a,
    input  logic [WIDTH-1:0] b,
    output logic [  WIDTH:0] total
);

  logic [WIDTH:0] result;

  adder_n #(
      .WIDTH(WIDTH)
  ) add (
      .a   (a),
      .b   (b),
      .cin (1'b0),
      .sum (result[WIDTH-1:0]),
      .cout(result[WIDTH])
  );

  if (OUTPUT_REG) begin : g_register
    always_ff @(posedge clk) total[WIDTH-1:0] <= result[WIDTH-1:0];
    assign total[WIDTH] = result[WIDTH];  // fault: the carry has no register
  end else begin : g_wire
    assign total = result;
  end

endmodule
