module send_fsm (
    input  logic clk,
    input  logic rst,
    input  logic start,
    input  logic last,
    output logic load,
    output logic busy
);

  typedef enum logic [1:0] {
    IDLE,
    LOADING,
    SHIFTING
  } state_t;

  state_t state, next_state;

  always_ff @(posedge clk) begin
    if (rst) state <= IDLE;
    else state <= next_state;
  end

  always_comb begin
    next_state = state;
    case (state)
      IDLE:     if (start) next_state = LOADING;
      LOADING:  next_state = SHIFTING;
      SHIFTING: if (last && start) next_state = LOADING;
                else if (last) next_state = IDLE;
      default:  next_state = IDLE;
    endcase
  end

  assign load = (state == LOADING);
  assign busy = (state != IDLE);

endmodule
