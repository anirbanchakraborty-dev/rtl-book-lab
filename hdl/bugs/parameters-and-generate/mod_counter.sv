module mod_counter #(
    parameter  int MODULUS = 10,
    localparam int WIDTH   = $clog2(MODULUS)
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             en,
    output logic [WIDTH-1:0] count,
    output logic             last
);

  if (MODULUS < 2) begin : g_check
    $error("MODULUS must be 2 or more");
  end

  assign last = en && (&count);  // fault: the largest value WIDTH bits hold

  always_ff @(posedge clk) begin
    if (rst || last) count <= '0;
    else if (en) count <= count + 1'b1;
  end

endmodule
