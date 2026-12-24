module send8 (
    input  logic       clk,
    input  logic       load,
    input  logic [7:0] data,
    output logic       sout
);

  logic [7:0] bits;

  always_ff @(posedge clk) begin
    if (load) bits <= data;
    else bits <= {bits[6:0], 1'b0};
  end

  assign sout = bits[6];

endmodule
