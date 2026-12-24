// listing:property
module still_valid
  import icmp::*;
(
    input header_t        request,
    input logic    [15:0] data
);

  // The sum of a whole message, with the carries added back in at the end.
  // It doesn't use the package's own add_ones, which is under test here.
  function automatic logic [15:0] total(input logic [63:0] header, input logic [15:0] rest);
    logic [18:0] sum;
    sum = 19'(header[63:48]) + 19'(header[47:32]) + 19'(header[31:16]) + 19'(header[15:0]);
    sum = sum + 19'(rest);
    sum = 19'(sum[15:0]) + 19'(sum[18:16]);
    sum = 19'(sum[15:0]) + 19'(sum[18:16]);
    return sum[15:0];
  endfunction

  header_t reply;
  logic asked;

  assign reply = reply_to(request);
  assign asked = request.kind == ECHO_REQUEST && total(request, data) == 16'hFFFF;

  always_comb begin
    if (asked) assert (total(reply, data) == 16'hFFFF);
    cover (asked);
  end

endmodule
// end:property
