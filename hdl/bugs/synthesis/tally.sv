module tally (
    input  logic       clk,
    input  logic       rst,
    input  logic       add,
    input  logic [3:0] amount,
    output logic [3:0] total
);

  always_ff @(posedge clk) begin
    if (add) total <= total + amount;
    else if (rst) total <= 4'd0;
  end

endmodule
