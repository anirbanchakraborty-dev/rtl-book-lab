// The planted fault: a word of the first input takes the place of an offer that still waits.
module merge_two (
    input  logic            clk,
    input  logic            rst,
    input  logic [1:0]      in_valid,
    output logic [1:0]      in_ready,
    input  logic [1:0][7:0] in_data,
    output logic            out_valid,
    input  logic            out_ready,
    output logic [7:0]      out_data
);

  // listing:body
  logic pick;

  assign pick      = !in_valid[0];
  assign out_valid = in_valid[pick];
  assign out_data  = in_data[pick];

  always_comb begin
    in_ready       = 2'b00;
    in_ready[pick] = out_ready;
  end
  // end:body

endmodule
