package icmp;

  // listing:kind
  typedef enum logic [7:0] {
    ECHO_REPLY   = 8'd0,
    REDIRECT     = 8'd5,
    ECHO_REQUEST = 8'd8
  } kind_t;
  // end:kind

  // listing:header
  typedef struct packed {
    logic [15:0] sequence_number;
    logic [15:0] identifier;
  } echo_t;

  typedef union packed {
    echo_t       echo;
    logic [31:0] gateway;
  } rest_t;

  typedef struct packed {
    kind_t       kind;
    logic [7:0]  code;
    logic [15:0] checksum;
    rest_t       rest;
  } header_t;
  // end:header

  // listing:functions
  // Add two numbers, and add the carry back in at the right.
  function automatic logic [15:0] add_ones(input logic [15:0] a, input logic [15:0] b);
    logic [16:0] sum;
    sum = {1'b0, a} + {1'b0, b};
    return sum[15:0] + 16'(sum[16]);
  endfunction

  // The answer to an echo request.
  function automatic header_t reply_to(input header_t request);
    header_t reply;
    reply          = request;
    reply.kind     = ECHO_REPLY;
    reply.checksum = add_ones(request.checksum, {ECHO_REQUEST, 8'd0});
    return reply;
  endfunction
  // end:functions

endpackage
