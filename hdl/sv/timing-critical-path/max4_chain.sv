module max4_chain (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    input  logic [7:0] d,
    output logic [7:0] largest
);
  logic [7:0] a_reg, b_reg, c_reg, d_reg;
  logic [7:0] max_ab, max_abc, max_all;

  // listing:compare
  assign max_ab  = (a_reg > b_reg) ? a_reg : b_reg;
  assign max_abc = (max_ab > c_reg) ? max_ab : c_reg;
  assign max_all = (max_abc > d_reg) ? max_abc : d_reg;
  // end:compare

  // listing:registers
  always_ff @(posedge clk) begin
    a_reg   <= a;
    b_reg   <= b;
    c_reg   <= c;
    d_reg   <= d;
    largest <= max_all;
  end
  // end:registers
endmodule
