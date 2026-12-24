module shared_divider #(
    parameter int SOURCE_BITS = 1,
    parameter int WIDTH       = 8,
    parameter int ADDR_BITS   = 2
) (
    input  logic                            clk,
    input  logic                            rst,
    input  logic [      2**SOURCE_BITS-1:0] in_valid,
    output logic [      2**SOURCE_BITS-1:0] in_ready,
    input  logic [2**SOURCE_BITS*WIDTH-1:0] in_a,
    input  logic [2**SOURCE_BITS*WIDTH-1:0] in_b,
    output logic                            out_valid,
    input  logic                            out_ready,
    output logic [         SOURCE_BITS-1:0] out_source,
    output logic [               WIDTH-1:0] out_quotient,
    output logic [               WIDTH-1:0] out_remainder
);

  // listing:requests
  localparam int SOURCES = 2 ** SOURCE_BITS;
  localparam int REQUEST = 2 * WIDTH;

  logic [SOURCES*REQUEST-1:0] requests;
  logic request_valid, request_ready;
  logic [    REQUEST-1:0] request;
  logic [SOURCE_BITS-1:0] request_source;

  for (genvar i = 0; i < SOURCES; i++) begin : g_join
    assign requests[i*REQUEST+:REQUEST] = {in_a[i*WIDTH+:WIDTH], in_b[i*WIDTH+:WIDTH]};
  end

  stream_arbiter #(
      .SOURCE_BITS(SOURCE_BITS),
      .WIDTH      (REQUEST)
  ) choose (
      .clk       (clk),
      .rst       (rst),
      .in_valid  (in_valid),
      .in_ready  (in_ready),
      .in_data   (requests),
      .out_valid (request_valid),
      .out_ready (request_ready),
      .out_data  (request),
      .out_source(request_source)
  );
  // end:requests

  // listing:divide
  logic answer_valid, answer_ready;
  logic [WIDTH-1:0] quotient, remainder;
  logic [SOURCE_BITS-1:0] source;

  serial_divider #(
      .WIDTH(WIDTH)
  ) divide (
      .clk          (clk),
      .rst          (rst),
      .in_valid     (request_valid),
      .in_ready     (request_ready),
      .in_a         (request[REQUEST-1:WIDTH]),
      .in_b         (request[WIDTH-1:0]),
      .out_valid    (answer_valid),
      .out_ready    (answer_ready),
      .out_quotient (quotient),
      .out_remainder(remainder)
  );

  always_ff @(posedge clk) begin
    if (request_valid && request_ready) source <= request_source;
  end
  // end:divide

  // listing:queue
  fifo #(
      .ADDR_BITS(ADDR_BITS),
      .WIDTH    (SOURCE_BITS + 2 * WIDTH)
  ) queue (
      .clk      (clk),
      .rst      (rst),
      .in_valid (answer_valid),
      .in_ready (answer_ready),
      .in_data  ({request_source, quotient, remainder}),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data ({out_source, out_quotient, out_remainder}),
      .count    ()
  );
  // end:queue

endmodule
