module pipelined_multiplier #(
    parameter int WIDTH  = 8,
    parameter int STAGES = 4
) (
    input  logic               clk,
    input  logic               rst,
    input  logic               in_valid,
    output logic               in_ready,
    input  logic [  WIDTH-1:0] in_a,
    input  logic [  WIDTH-1:0] in_b,
    input  logic               in_last,
    output logic               out_valid,
    input  logic               out_ready,
    output logic [2*WIDTH-1:0] out_product,
    output logic               out_last
);

  // listing:signals
  localparam int BITS = WIDTH / STAGES;

  logic [STAGES:0] valid, last;
  logic [STAGES:0][WIDTH-1:0] a, high, low;
  logic advance;

  assign advance  = !out_valid || out_ready;
  assign in_ready = advance;

  always_comb begin
    valid[0] = in_valid;
    last[0]  = in_last;
    a[0]     = in_a;
    high[0]  = '0;
    low[0]   = in_b;
  end
  // end:signals

  // listing:stages
  for (genvar i = 0; i < STAGES; i++) begin : stage
    logic [WIDTH+BITS-1:0] sum;

    assign sum = (WIDTH + BITS)'(high[i]) + a[0] * low[i][BITS-1:0];  // the fault

    always_ff @(posedge clk) begin
      if (rst) valid[i+1] <= 1'b0;
      else if (advance) valid[i+1] <= valid[i];
      if (advance) begin
        last[i+1] <= last[i];
        a[i+1]    <= a[i];
        {high[i+1], low[i+1]} <= (2 * WIDTH)'({sum, low[i]} >> BITS);
      end
    end
  end
  // end:stages

  // listing:outputs
  assign out_valid   = valid[STAGES];
  assign out_last    = last[STAGES];
  assign out_product = {high[STAGES], low[STAGES]};
  // end:outputs

endmodule
