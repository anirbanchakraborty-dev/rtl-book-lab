// Collects eight bytes and gives them as one header.
module header_unpacker (
    input  logic                clk,
    input  logic                rst,
    input  logic                in_valid,
    output logic                in_ready,
    input  logic          [7:0] in_byte,
    output logic                out_valid,
    input  logic                out_ready,
    output icmp::header_t       header
);

  // listing:body
  logic [63:0] bytes;
  logic [ 3:0] count;

  assign in_ready  = !count[3];
  assign out_valid = count[3];
  assign header    = icmp::header_t'(bytes);

  always_ff @(posedge clk) begin
    if (rst) begin
      count <= 0;
    end else if (in_valid && in_ready) begin
      count <= count + 1;
    end else if (out_valid && out_ready) begin
      count <= 0;
    end
    if (in_valid && in_ready) bytes <= {bytes[55:0], in_byte};
  end
  // end:body

endmodule
