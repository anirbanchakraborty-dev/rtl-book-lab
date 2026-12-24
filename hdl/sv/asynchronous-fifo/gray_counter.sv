module gray_counter #(
    parameter int WIDTH = 4
) (
    input  logic             clk,
    input  logic             rst,
    input  logic             enable,
    output logic [WIDTH-1:0] bin,
    output logic [WIDTH-1:0] gray
);

  // listing:body
  logic [WIDTH-1:0] bin_next;

  assign bin_next = bin + WIDTH'(enable);

  always_ff @(posedge clk) begin
    if (rst) begin
      bin  <= '0;
      gray <= '0;
    end else begin
      bin  <= bin_next;
      gray <= bin_next ^ (bin_next >> 1);
    end
  end
  // end:body

endmodule
