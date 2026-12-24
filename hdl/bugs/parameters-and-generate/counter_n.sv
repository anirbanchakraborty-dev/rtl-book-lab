module counter_n #(
    parameter int WIDTH = 8
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             en,
    output logic [WIDTH-1:0] count
);

  always_ff @(posedge clk) begin
    if (rst) count <= '0;
    else if (en) count[7:0] <= count[7:0] + 1'b1;  // fault: eight bits, whatever WIDTH is
  end

endmodule
