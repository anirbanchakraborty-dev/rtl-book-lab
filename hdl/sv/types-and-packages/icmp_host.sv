// Answers echo requests and remembers the gateway of a redirect message.
module icmp_host
  import icmp::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic        in_valid,
    output logic        in_ready,
    input  logic [ 7:0] in_byte,
    output logic        out_valid,
    input  logic        out_ready,
    output logic [ 7:0] out_byte,
    output logic [15:0] last_ping,
    output logic [31:0] gateway
);

  header_t request;
  logic request_valid, request_ready;
  logic reply_valid, reply_ready;

  header_unpacker unpack (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_byte  (in_byte),
      .out_valid(request_valid),
      .out_ready(request_ready),
      .header   (request)
  );

  // listing:decide
  logic is_ping;

  assign is_ping       = request.kind == ECHO_REQUEST && request.code == 0;
  assign reply_valid   = request_valid && is_ping;
  assign request_ready = reply_ready || !is_ping;

  always_ff @(posedge clk) begin
    if (rst) begin
      last_ping <= 0;
      gateway   <= 0;
    end else if (request_valid && request_ready) begin
      if (is_ping) last_ping <= request.rest.echo.sequence_number;
      if (request.kind == REDIRECT) gateway <= request.rest.gateway;
    end
  end
  // end:decide

  // listing:reply
  header_packer pack (
      .clk      (clk),
      .rst      (rst),
      .in_valid (reply_valid),
      .in_ready (reply_ready),
      .header   (reply_to(request)),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_byte (out_byte)
  );
  // end:reply

endmodule
