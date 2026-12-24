// An accumulator whose data type is a parameter.
module acc #(parameter type T = logic [3:0]) (
    input  logic clk,
    input  logic rst,
    input  T     d,
    output T     q
);
  always_ff @(posedge clk) begin
    if (rst) q <= '0;
    else q <= q + d;
  end
endmodule

module dut (
    input  logic        clk,
    input  logic        rst,
    input  logic [11:0] d,
    output logic [11:0] q
);
  acc #(.T(logic [11:0])) u (.clk(clk), .rst(rst), .d(d), .q(q));
endmodule
