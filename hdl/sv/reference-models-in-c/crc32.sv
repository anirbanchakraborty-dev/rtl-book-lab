// The CRC-32 of a message, one byte in each clock cycle. `crc` belongs to the bytes so far.
module crc32 (
    input  logic        clk,
    input  logic        rst,
    input  logic        start,
    input  logic        in_valid,
    input  logic [ 7:0] in_byte,
    output logic [31:0] crc
);

  // listing:body
  logic [31:0] state, from;

  function automatic logic [31:0] after_byte(input logic [31:0] value, input logic [7:0] data);
    logic [31:0] rest;
    rest = value ^ 32'(data);
    for (int i = 0; i < 8; i++) begin
      rest = rest[0] ? (rest >> 1) ^ 32'hedb8_8320 : rest >> 1;
    end
    return rest;
  endfunction

  assign from = start ? '1 : state;
  assign crc  = ~state;

  always_ff @(posedge clk) begin
    if (rst) state <= '1;
    else if (in_valid) state <= after_byte(from, in_byte);
    else state <= from;
  end
  // end:body

endmodule
