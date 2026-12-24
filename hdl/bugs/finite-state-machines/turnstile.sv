module turnstile (
    input  logic clk,
    input  logic rst,
    input  logic coin,
    input  logic push,
    output logic gate_open
);

  typedef enum logic {
    LOCKED,
    UNLOCKED
  } state_t;

  state_t state, next_state;

  always_ff @(posedge clk) begin
    if (rst) state <= LOCKED;
    else state <= next_state;
  end

  always_comb begin
    next_state = state;
    case (state)
      LOCKED:   if (coin || push) next_state = UNLOCKED;
      UNLOCKED: if (push) next_state = LOCKED;
    endcase
  end

  assign gate_open = (state == UNLOCKED);

endmodule
