// Planted fault: a latch, which follows d for as long as clk is 1.
module dff (
    input  logic clk,
    input  logic d,
    output logic q
);

  always_latch begin
    if (clk) q <= d;
  end

endmodule
