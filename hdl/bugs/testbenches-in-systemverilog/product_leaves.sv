module serial_multiplier #(
    parameter int WIDTH = 8
) (
    input logic clk,
    input logic rst,
    input logic in_valid,
    output logic in_ready,
    input logic [WIDTH-1:0] in_a,
    input logic [WIDTH-1:0] in_b,
    output logic out_valid,
    input logic out_ready,
    output logic [2*WIDTH-1:0] out_product
);

  if (WIDTH < 2) begin : g_check
    $error("WIDTH must be 2 or more");
  end

  // listing:control
  logic busy;
  logic [$clog2(WIDTH)-1:0] count;
  logic load, last;

  assign in_ready = !busy && !out_valid;
  assign load     = in_valid && in_ready;
  assign last     = (count == $clog2(WIDTH)'(WIDTH - 1));

  always_ff @(posedge clk) begin
    if (rst) begin
      busy      <= 1'b0;
      out_valid <= 1'b0;
    end else if (load) begin
      busy <= 1'b1;
    end else if (busy && last) begin
      busy      <= 1'b0;
      out_valid <= 1'b1;
      // The planted fault: the product leaves after one cycle, taken or not.
    end else begin
      out_valid <= 1'b0;
    end
    if (load) count <= '0;
    else if (busy && !last) count <= count + 1'b1;
  end
  // end:control

  // listing:datapath
  logic [WIDTH-1:0] a, high, low;
  logic [WIDTH:0] sum;

  assign sum = {1'b0, high} + (low[0] ? {1'b0, a} : '0);

  always_ff @(posedge clk) begin
    if (load) begin
      a    <= in_a;
      high <= '0;
      low  <= in_b;
    end else if (busy) begin
      {high, low} <= {sum, low[WIDTH-1:1]};
    end
  end

  assign out_product = {high, low};
  // end:datapath


endmodule
