module tick10 (
    input  logic clk,
    input  logic rst,
    output logic tick
);

  localparam logic [3:0] LAST = 4'd10;

  logic [3:0] count;

  always_ff @(posedge clk) begin
    if (rst || tick) count <= 4'd0;
    else count <= count + 4'd1;
  end

  assign tick = (count == LAST);

endmodule
