module counter3 (
    input  logic       clk,
    input  logic       rst,
    output logic [2:0] count
);

  always_ff @(posedge clk) begin
    count <= count + 3'd1;
  end

endmodule
