module serial_divider #(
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
    output logic [WIDTH-1:0] out_quotient,
    output logic [WIDTH-1:0] out_remainder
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
    end else if (out_ready) begin
      out_valid <= 1'b0;
    end
    if (load) count <= '0;
    else if (busy && !last) count <= count + 1'b1;
  end
  // end:control

  // listing:datapath
  logic [WIDTH-1:0] b, remainder, quotient;
  logic [WIDTH:0] shifted, difference;
  logic fits;

  assign shifted    = {remainder, quotient[WIDTH-1]};
  assign difference = shifted - {1'b0, b};
  assign fits       = (shifted > {1'b0, b});  // BUG: an equal number fits too

  always_ff @(posedge clk) begin
    if (load) begin
      b         <= in_b;
      remainder <= '0;
      quotient  <= in_a;
    end else if (busy) begin
      remainder <= fits ? difference[WIDTH-1:0] : shifted[WIDTH-1:0];
      quotient  <= {quotient[WIDTH-2:0], fits};
    end
  end

  assign out_quotient  = quotient;
  assign out_remainder = remainder;
  // end:datapath


endmodule
