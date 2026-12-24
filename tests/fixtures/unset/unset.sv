// A register that nothing ever resets.
module unset (
    input  logic        clk,
    input  logic        load,
    output logic [31:0] value
);

  always_ff @(posedge clk) if (load) value <= 32'd1;

endmodule
