// While a line keeps asking, at most three others may be served before it.
module waiting #(
    parameter bit FIXED = 1'b0
) (
    input logic       clk,
    input logic       rst,
    input logic [3:0] req,
    input logic       accept
);

  logic [3:0] grant;

  if (FIXED) begin : gen_fixed
    fixed_arbiter #(
        .N(4)
    ) dut (
        .req  (req),
        .grant(grant)
    );
  end else begin : gen_turns
    round_robin #(
        .N(4)
    ) dut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .accept(accept),
        .grant(grant)
    );
  end

  // listing:property
  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  logic [3:0] served;
  assign served = accept ? grant : 4'b0000;

  // Each line counts how many others were served while it kept asking.
  for (genvar i = 0; i < 4; i++) begin : gen_line
    logic [2:0] others;
    always_ff @(posedge clk)
      if (rst || !req[i] || served[i]) others <= 0;
      else if (served != 0 && others != 4) others <= others + 1;
    always_comb if (started) assert (others <= 3);
  end
  // end:property

  always_comb begin
    assert ((grant & ~req) == 0);
    assert ((grant & (grant - 1)) == 0);
    assert ((grant != 0) == (req != 0));
  end

endmodule
