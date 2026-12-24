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

  // listing:body
  logic [          N-1:0] grant;
  logic                   free;
  logic [      WIDTH-1:0] word;
  logic [SOURCE_BITS-1:0] source;

  round_robin #(
      .N(N)
  ) turns (
      .clk   (clk),
      .rst   (rst),
      .req   (in_valid),
      .accept(free),
      .grant (grant)
  );

  // The planted fault: the choice goes to the output without a register.
  assign free     = out_ready;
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

  assign out_valid  = in_valid != 0;
  assign out_data   = word;
  assign out_source = source;
  // end:body

endmodule
