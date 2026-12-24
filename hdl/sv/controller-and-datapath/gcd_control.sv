module gcd_control (
    input  logic clk,
    input  logic rst,
    input  logic start,
    input  logic a_less,
    input  logic b_zero,
    output logic load,
    output logic swap,
    output logic subtract,
    output logic done
);

  typedef enum logic [1:0] {
    IDLE,
    RUN,
    FINISHED
  } state_t;

  state_t state, next_state;

  always_ff @(posedge clk) begin
    if (rst) state <= IDLE;
    else state <= next_state;
  end

  always_comb begin
    next_state = state;
    load       = 1'b0;
    swap       = 1'b0;
    subtract   = 1'b0;
    case (state)
      IDLE:
      if (start) begin
        load       = 1'b1;
        next_state = RUN;
      end
      RUN:
      if (b_zero) next_state = FINISHED;
      else if (a_less) swap = 1'b1;
      else subtract = 1'b1;
      default: next_state = IDLE;
    endcase
  end

  assign done = (state == FINISHED);

endmodule
