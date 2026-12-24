// Planted fault: q goes to 0 when en is 0, instead of keeping its value.
module dff_en (
    input  logic clk,
    input  logic en,
    input  logic d,
    output logic q
);

  always_ff @(posedge clk) begin
    if (en) q <= d;
    else q <= 1'b0;
  end

endmodule
