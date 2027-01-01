// Sends a byte as a start bit, eight data bits with the lowest first, and a stop bit.
module uart_tx (
    input  logic       clk,
    input  logic       rst,
    input  logic       tick,
    input  logic       in_valid,
    output logic       in_ready,
    input  logic [7:0] in_data,
    output logic       busy,
    output logic       tx
);

  // listing:body
  logic [9:0] frame;
  logic [3:0] left, phase;
  logic bit_over;

  assign bit_over = phase == 4'd15;
  assign busy     = left != 0;
  assign in_ready = tick && (left == 0 || (left == 1 && bit_over));
  assign tx       = frame[0];

  always_ff @(posedge clk) begin
    if (rst) begin
      frame <= '1;
      left  <= '0;
      phase <= '0;
    end else if (in_valid && in_ready) begin
      frame <= {1'b1, in_data, 1'b0};
      left  <= 4'd10;
      phase <= '0;
    end else if (tick && busy) begin
      phase <= phase + 1'b1;
      if (bit_over) begin
        frame <= {1'b1, frame[9:1]};
        left  <= left - 1'b1;
      end
    end
  end
  // end:body

endmodule
