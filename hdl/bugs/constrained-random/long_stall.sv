module stream_arbiter #(
    parameter int SOURCE_BITS = 2,
    parameter int WIDTH       = 8
) (
    input  logic                            clk,
    input  logic                            rst,
    input  logic [      2**SOURCE_BITS-1:0] in_valid,
    output logic [      2**SOURCE_BITS-1:0] in_ready,
    input  logic [2**SOURCE_BITS*WIDTH-1:0] in_data,
    output logic                            out_valid,
    input  logic                            out_ready,
    output logic [               WIDTH-1:0] out_data,
    output logic [         SOURCE_BITS-1:0] out_source
);

  localparam int N = 2 ** SOURCE_BITS;

  logic [          N-1:0] grant;
  logic                   free;
  logic [      WIDTH-1:0] word;
  logic [SOURCE_BITS-1:0] source;
  logic [            3:0] stalled;

  round_robin #(
      .N(N)
  ) turns (
      .clk   (clk),
      .rst   (rst),
      .req   (in_valid),
      .accept(free),
      .grant (grant)
  );

  assign free     = !out_valid || out_ready;
  assign in_ready = free ? grant : '0;

  // The grant has at most one 1, which picks the word and its number.
  always_comb begin
    word   = '0;
    source = '0;
    for (int i = 0; i < N; i++)
    if (grant[i]) begin
      word   = in_data[i*WIDTH+:WIDTH];
      source = i[SOURCE_BITS-1:0];
    end
  end

  // The planted fault: a word that has waited for 16 clocks is given up.
  always_ff @(posedge clk) begin
    if (rst || free) stalled <= '0;
    else stalled <= stalled + 1'b1;
    if (rst || (!free && stalled == 15)) out_valid <= 1'b0;
    else if (free) out_valid <= in_valid != 0;
    if (free) begin
      out_data   <= word;
      out_source <= source;
    end
  end

endmodule
