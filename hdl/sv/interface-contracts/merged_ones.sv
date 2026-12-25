// Counts the ones of the words of two streams.
module merged_ones (
    input  logic            clk,
    input  logic            rst,
    input  logic [1:0]      in_valid,
    output logic [1:0]      in_ready,
    input  logic [1:0][7:0] in_data,
    output logic            out_valid,
    input  logic            out_ready,
    output logic [3:0]      out_data
);

  // listing:body
  logic       word_valid;
  logic       word_ready;
  logic [7:0] word;

  merge_two merge (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(word_valid),
      .out_ready(word_ready),
      .out_data (word)
  );

  ones_in_place ones (
      .clk      (clk),
      .rst      (rst),
      .in_valid (word_valid),
      .in_ready (word_ready),
      .in_data  (word),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data)
  );
  // end:body

endmodule
