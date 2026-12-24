module updown8 (
    input  logic       clk,
    input  logic       rst,
    input  logic       load,
    input  logic [7:0] start,
    input  logic       en,
    input  logic       down,
    output logic [7:0] count
);

  always_ff @(posedge clk) begin
    if (rst) count <= 8'd0;
    else if (load) count <= start;
    else if (en) begin
      if (down) count <= count - 8'd1;
      else count <= count + 8'd1;
    end
  end

endmodule
