module word_crossing #(
    parameter int WIDTH  = 8,
    parameter int STAGES = 2
) (
    input  logic             in_clk,
    input  logic             in_rst,
    input  logic             in_valid,
    output logic             in_ready,
    input  logic [WIDTH-1:0] in_data,
    input  logic             out_clk,
    input  logic             out_rst,
    output logic             out_valid,
    input  logic             out_ready,
    output logic [WIDTH-1:0] out_data
);

  // listing:source
  logic request, request_seen;
  logic answer, answer_seen;
  logic [WIDTH-1:0] word;

  // The domain of in_clk
  assign in_ready = request == answer_seen;

  always_ff @(posedge in_clk) begin
    if (in_rst) request <= 1'b0;
    else if (in_valid && in_ready) request <= !request;

    if (in_valid && in_ready) word <= in_data;
  end

  synchronizer #(
      .STAGES(STAGES)
  ) answer_to_in (
      .clk(in_clk),
      .rst(in_rst),
      .d  (answer),
      .q  (answer_seen)
  );
  // end:source

  // listing:sink
  // The domain of out_clk
  synchronizer #(
      .STAGES(STAGES)
  ) request_to_out (
      .clk(out_clk),
      .rst(out_rst),
      .d  (request),
      .q  (request_seen)
  );

  assign out_valid = request_seen != answer;
  assign out_data  = word;

  always_ff @(posedge out_clk) begin
    if (out_rst) answer <= 1'b0;
    else if (out_valid && out_ready) answer <= !answer;
  end
  // end:sink

endmodule
