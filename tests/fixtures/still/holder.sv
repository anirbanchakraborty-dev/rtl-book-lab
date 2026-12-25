// A register without a reset, which keeps its value until load is 1.
module holder (
    input  logic       clk,
    input  logic       load,
    input  logic [7:0] d,
    output logic [7:0] q
);
  always_ff @(posedge clk) if (load) q <= d;
endmodule
