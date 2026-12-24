module detect101_mealy (
    input  logic clk,
    input  logic rst,
    input  logic din,
    output logic found
);

  typedef enum logic [1:0] {
    NONE,
    GOT1,
    GOT10
  } state_t;

  state_t state, next_state;

  always_ff @(posedge clk) begin
    if (rst) state <= NONE;
    else state <= next_state;
  end

  always_comb begin
    next_state = state;
    case (state)
      NONE:    if (din) next_state = GOT1;
      GOT1:    if (!din) next_state = GOT10;
      GOT10:   if (din) next_state = GOT1;
               else next_state = NONE;
      default: next_state = NONE;
    endcase
  end

  assign found = (state == GOT10) && din;

endmodule
