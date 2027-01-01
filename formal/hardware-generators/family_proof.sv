// The rules of a FIFO of any depth, written only about its ports. DUT names the design and DEPTH its size.
module family_proof (
    input logic       clk,
    input logic       rst,
    input logic       in_valid,
    input logic       out_ready,
    input logic       choose,
    input logic [7:0] in_data
);

  localparam int COUNT_BITS = $clog2(`DEPTH + 1);

  logic in_ready, out_valid;
  logic [7:0] out_data;
  logic [COUNT_BITS-1:0] count;

  // listing:design
  `DUT dut (
      .clk      (clk),
      .rst      (rst),
      .in_valid (in_valid),
      .in_ready (in_ready),
      .in_data  (in_data),
      .out_valid(out_valid),
      .out_ready(out_ready),
      .out_data (out_data),
      .count    (count)
  );
  // end:design

  // listing:rules
  logic entered, left;
  logic known = 1'b0;
  logic [COUNT_BITS-1:0] held = '0;  // the words that must be inside
  logic following = 1'b0;            // one word is being followed
  logic [COUNT_BITS-1:0] ahead = '0; // the words in front of it
  logic [7:0] word = '0;             // its value

  assign entered = in_valid && in_ready;
  assign left    = out_valid && out_ready;

  always_ff @(posedge clk) begin
    known <= 1'b1;
    if (rst) begin
      held      <= '0;
      following <= 1'b0;
    end else begin
      held <= held + COUNT_BITS'(entered) - COUNT_BITS'(left);
      if (!following && entered && choose) begin
        following <= 1'b1;
        ahead     <= held - COUNT_BITS'(left);
        word      <= in_data;
      end else if (following && left) begin
        if (ahead == 0) following <= 1'b0;
        else ahead <= ahead - 1'b1;
      end
    end
  end

  always_comb begin
    if (!known) assume (rst);
    if (known && !rst) begin
      right_count : assert (count == held);
      room_until_full : assert (in_ready == (held != COUNT_BITS'(`DEPTH)));
      offer_until_empty : assert (out_valid == (held != 0));
      right_word : assert (!following || ahead != 0 || out_data == word);
    end
  end
  // end:rules

endmodule
