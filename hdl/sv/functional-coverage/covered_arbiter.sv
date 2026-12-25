// The stream arbiter with a covergroup that watches it. For simulation only.
module covered_arbiter #(
    parameter int SOURCE_BITS = 2,
    parameter int WIDTH = 8
) (
    input  logic                            clk,
    input  logic                            rst,
    input  logic [      2**SOURCE_BITS-1:0] in_valid,
    output logic [      2**SOURCE_BITS-1:0] in_ready,
    input  logic [2**SOURCE_BITS*WIDTH-1:0] in_data,
    output logic                            out_valid,
    input  logic                            out_ready,
    output logic [               WIDTH-1:0] out_data,
    output logic [         SOURCE_BITS-1:0] out_source,
    output real                             reached
);

  localparam int N = 2 ** SOURCE_BITS;

  stream_arbiter #(
      .SOURCE_BITS(SOURCE_BITS),
      .WIDTH(WIDTH)
  ) arbiter (
      .clk(clk),
      .rst(rst),
      .in_valid(in_valid),
      .in_ready(in_ready),
      .in_data(in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data(out_data),
      .out_source(out_source)
  );

  // The clocks without an offer since the last accepted word.
  int  silence;
  wire accepted = |(in_valid & in_ready) && !rst;

  always_ff @(posedge clk) begin
    if (rst || accepted) silence <= 0;
    else if (in_valid == 0) silence <= silence + 1;
  end

  // verilog_format: off
  // listing:covergroup
  covergroup wake_ups @(posedge clk iff accepted);
    quiet: coverpoint silence {
      bins none        = {0};
      bins brief       = {[1 : 7]};
      bins long_enough = {[8 : $]};
    }
    offers: coverpoint $countones(in_valid) {
      bins inputs[] = {[1 : N]};
    }
    wake: cross quiet, offers;
  endgroup

  wake_ups cover_wakes = new;
  // end:covergroup
  // verilog_format: on

  always_ff @(negedge clk) reached <= cover_wakes.wake.get_inst_coverage();

endmodule
