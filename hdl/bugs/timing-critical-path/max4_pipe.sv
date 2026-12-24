module max4_pipe (
    input  logic       clk,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    input  logic [7:0] d,
    output logic [7:0] largest
);
  logic [7:0] a_reg, b_reg, c_reg, d_reg;
  logic [7:0] max_ab, max_cd, max_all;
  logic [7:0] ab_reg, cd_reg;

  // listing:compare
  assign max_ab  = (a_reg > b_reg) ? a_reg : b_reg;
  assign max_cd  = (c_reg > d_reg) ? c_reg : d_reg;
  assign max_all = (ab_reg > max_cd) ? ab_reg : max_cd;
  // end:compare

  // listing:registers
  always_ff @(posedge clk) begin
    a_reg   <= a;
    b_reg   <= b;
    c_reg   <= c;
    d_reg   <= d;
    ab_reg  <= max_ab;
    cd_reg  <= max_cd;
    largest <= max_all;
  end
  // end:registers
endmodule
