module tally (
    input  logic       clk,
    input  logic       rst,
    input  logic       add,
    input  logic [3:0] amount,
    output logic [3:0] total
);

  always_ff @(posedge clk) begin
    if (rst) total <= 4'd0;
    else if (add) total <= total + amount;
  end

endmodule
