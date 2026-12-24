module sine_rom (
    input  logic       clk,
    input  logic [7:0] angle,
    output logic [7:0] height
);

  // listing:body
  logic [7:0] heights[256];

  initial $readmemh("sine.hex", heights);

  always_ff @(posedge clk) height <= heights[angle];
  // end:body

endmodule
