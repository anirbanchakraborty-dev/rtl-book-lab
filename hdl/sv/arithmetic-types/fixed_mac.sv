module fixed_mac (
    input  logic               clk,
    input  logic               reset,
    input  logic               valid,
    input  logic               first,
    input  logic signed [ 7:0] x,
    input  logic signed [ 7:0] c,
    output logic signed [19:0] total,
    output logic signed [ 7:0] y
);

  // listing:body
  logic signed [15:0] product;

  assign product = x * c;

  always_ff @(posedge clk) begin
    if (reset) total <= '0;
    else if (valid) begin
      if (first) total <= 20'(product);
      else total <= total + 20'(product);
    end
  end

  round_saturate to_output (
      .value(total),
      .y(y)
  );
  // end:body

endmodule
