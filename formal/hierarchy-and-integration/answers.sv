// Every answer belongs to the oldest request that has none yet, and to its source.
module answers (
    input logic       clk,
    input logic       rst,
    input logic [1:0] in_valid,
    input logic [3:0] in_a,
    input logic [3:0] in_b,
    input logic       out_ready
);

  logic [1:0] in_ready;
  logic out_valid, out_source;
  logic [1:0] out_quotient, out_remainder;

  shared_divider #(
      .SOURCE_BITS(1),
      .WIDTH(2),
      .ADDR_BITS(1)
  ) dut (
      .*
  );

  // listing:property
  logic started = 1'b0;
  logic [2:0] sent = '0, answered = '0;
  logic [2:0] owed;
  logic [4:0] kept [4];
  logic taken, by;
  logic source;
  logic [1:0] a, b;

  assign owed = sent - answered;
  assign taken = |(in_valid & in_ready);
  assign by = in_ready[1];
  assign {source, a, b} = kept[answered[1:0]];

  always_ff @(posedge clk) begin
    started <= 1'b1;
    if (!rst && taken) begin
      kept[sent[1:0]] <= {by, in_a[2*by+:2], in_b[2*by+:2]};
      sent <= sent + 1'b1;
    end
    if (!rst && out_valid && out_ready) answered <= answered + 1'b1;
  end

  always_comb begin
    assume (rst == !started);
    if (started) begin
      assert (in_ready != 2'b11);
      assert (owed <= 4);
      if (out_valid) begin
        assert (owed > 0);
        assert (out_source == source);
        if (b != 0) begin
          assert (4'(out_quotient) * b + out_remainder == 4'(a));
          assert (out_remainder < b);
        end
      end
    end
  end
  // end:property

endmodule
