module decade_counter (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    output logic [3:0] count
);

  always_ff @(posedge clk) begin
    if (rst) begin
      count <= 4'd0;
    end else if (en) begin
      if (count == 4'd10) count <= 4'd0;
      else count <= count + 4'd1;
    end
  end

endmodule
