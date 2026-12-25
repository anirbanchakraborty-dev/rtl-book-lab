// STAGES skid buffers in a row, with a counter on the last link.
module skid_chain #(
    parameter int WIDTH  = 8,
    parameter int STAGES = 3
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data,
    output logic [      7:0] count
);
  // listing:links
  stream_if #(.WIDTH(WIDTH)) links[STAGES+1] ();

  for (genvar i = 0; i < STAGES; i++) begin : g_stage
    skid_stage #(
        .WIDTH(WIDTH)
    ) stage (
        .clk(clk),
        .rst(rst),
        .upstream(links[i]),
        .downstream(links[i+1])
    );
  end

  word_counter counter (
      .clk  (clk),
      .rst  (rst),
      .link (links[STAGES]),
      .count(count)
  );
  // end:links

  // listing:ends
  assign links[0].valid = in_valid;
  assign links[0].data = in_data;
  assign in_ready = links[0].ready;

  assign out_valid = links[STAGES].valid;
  assign out_data = links[STAGES].data;
  assign links[STAGES].ready = out_ready;
  // end:ends
endmodule
