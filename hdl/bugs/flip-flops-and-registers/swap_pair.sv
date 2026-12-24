// Planted fault: = in place of <=, so b takes the value a has just been given.
module swap_pair (
    input  logic       clk,
    input  logic       load,
    input  logic [7:0] a_in,
    input  logic [7:0] b_in,
    output logic [7:0] a,
    output logic [7:0] b
);

  always_ff @(posedge clk) begin
    if (load) begin
      a = a_in;
      b = b_in;
    end else begin
      a = b;
      b = a;
    end
  end

endmodule
