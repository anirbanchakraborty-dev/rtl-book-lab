// Receives a byte: finds the start bit, then looks at the middle of every bit.
module uart_rx (
    input  logic       clk,
    input  logic       rst,
    input  logic       tick,
    input  logic       rx,
    output logic       out_valid,
    output logic [7:0] out_data,
    output logic       out_error
);

  typedef enum logic [2:0] {
    IDLE,
    START,
    DATA,
    STOP,
    RECOVER
  } state_t;

  state_t state;
  logic low, middle;
  logic [3:0] phase;
  logic [2:0] index;

  // listing:line
  // The synchronizer starts at 0 and a quiet line is 1, so it carries the opposite of the line.
  synchronizer line (
      .clk,
      .rst,
      .d(!rx),
      .q(low)
  );
  // end:line

  // listing:states
  assign middle = phase == 4'd15 || (state == START && phase == 4'd6);

  always_ff @(posedge clk) begin
    out_valid <= 1'b0;
    if (rst) begin
      state     <= IDLE;
      phase     <= '0;
      index     <= '0;
      out_data  <= '0;
      out_error <= 1'b0;
    end else if (tick) begin
      phase <= middle || state == IDLE ? '0 : phase + 1'b1;
      case (state)
        IDLE: if (low) state <= START;
        START:
        if (middle) begin
          state <= IDLE;
          if (low) state <= DATA;
        end
        DATA:
        if (middle) begin
          out_data <= {!low, out_data[7:1]};
          index    <= index + 1'b1;
          if (index == 3'd7) state <= STOP;
        end
        STOP:
        if (middle) begin
          out_valid <= 1'b1;
          out_error <= low;
          state     <= IDLE;
          if (low) state <= RECOVER;
        end
        default: if (!low) state <= IDLE;  // RECOVER
      endcase
    end
  end
  // end:states

endmodule
