module gcd_datapath (
    input  logic       clk,
    input  logic       load,
    input  logic       swap,
    input  logic       subtract,
    input  logic [7:0] a_in,
    input  logic [7:0] b_in,
    output logic [7:0] a,
    output logic       a_less,
    output logic       b_zero
);

  logic [7:0] a_reg, b_reg;

  always_ff @(posedge clk) begin
    if (load) begin
      a_reg <= a_in;
      b_reg <= b_in;
    end else if (swap) begin
      a_reg <= b_reg;
      b_reg <= a_reg;
    end else if (subtract) begin
      a_reg <= a_reg - b_reg;
    end
  end

  assign a      = a_reg;
  assign a_less = (a_reg <= b_reg);
  assign b_zero = (b_reg == 8'd0);

endmodule
