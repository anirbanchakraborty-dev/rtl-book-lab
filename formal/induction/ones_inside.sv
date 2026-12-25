// The rules of serial_ones with three more about its registers, which the proof script makes visible as outputs.
module ones_inside (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic [7:0] in_data,
    input logic       out_ready
);

  logic       in_ready;
  logic       out_valid;
  logic [3:0] out_data;
  logic       busy;
  logic [2:0] place;
  logic [7:0] rest;

  logic       started = 1'b0;
  logic       waiting;
  logic [3:0] offered;
  logic [3:0] since;
  logic [7:0] word;
  logic [7:0] done;

  serial_ones dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data),
      .busy     (busy),
      .place    (place),
      .rest     (rest)
  );

  always_ff @(posedge clk) begin
    started <= 1'b1;
    waiting <= out_valid && !out_ready;
    offered <= out_data;
    if (in_valid && in_ready) begin
      since <= 4'd1;
      word  <= in_data;
    end else if (since == 4'd9) begin
      since <= '0;
    end else if (since != '0) begin
      since <= since + 1'b1;
    end
    if (rst) begin
      waiting <= 1'b0;
      since   <= '0;
    end
  end

  always_comb if (!started) assume (rst);

  // listing:helpers
  assign done = (8'd1 << place) - 1'b1;

  always_comb begin
    if (started && !rst && busy) begin
      same_place : assert (since == place + 4'd1);
      same_rest : assert (rest == word >> place);
      count_so_far : assert (out_data == 4'($countones(word & done)));
    end
  end
  // end:helpers

  always_comb begin
    if (started && !rst) begin
      if (waiting) begin
        offer_stands : assert (out_valid);
        result_stands : assert (out_data == offered);
      end
      if (since != '0) begin
        takes_eight : assert (out_valid == (since == 4'd9));
        closed_while_busy : assert (!in_ready);
      end
      if (since == 4'd9) begin
        counts_ones : assert (out_data == 4'($countones(word)));
      end
    end
  end

endmodule
