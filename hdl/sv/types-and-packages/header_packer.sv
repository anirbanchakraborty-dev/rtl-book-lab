// Takes one header and sends its eight bytes, the leftmost first.
module header_packer (
    input  logic                clk,
    input  logic                rst,
    input  logic                in_valid,
    output logic                in_ready,
    input  icmp::header_t       header,
    output logic                out_valid,
    input  logic                out_ready,
    output logic          [7:0] out_byte
);

  // listing:body
  logic [63:0] bytes;
  logic [ 3:0] left;

  assign in_ready  = left == 0;
  assign out_valid = left != 0;
  assign out_byte  = bytes[63:56];

  always_ff @(posedge clk) begin
    if (rst) begin
      left <= 0;
    end else if (in_valid && in_ready) begin
      left <= 8;
    end else if (out_valid && out_ready) begin
      left <= left - 1;
    end
    if (in_valid && in_ready) bytes <= header;
    else if (out_valid && out_ready) bytes <= {bytes[55:0], 8'd0};
  end
  // end:body

endmodule
