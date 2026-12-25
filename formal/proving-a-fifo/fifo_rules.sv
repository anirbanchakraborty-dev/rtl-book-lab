// The rules of a FIFO, written only about its ports, so that they fit every design with these ports.
module fifo_rules #(
    parameter int ADDR_BITS = 3,
    parameter int WIDTH     = 8
) (
    input logic               clk,
    input logic               rst,
    input logic               in_valid,
    input logic               in_ready,
    input logic [  WIDTH-1:0] in_data,
    input logic               out_valid,
    input logic               out_ready,
    input logic [  WIDTH-1:0] out_data,
    input logic [ADDR_BITS:0] count,
    input logic               choose
);

  localparam int DEPTH = 2 ** ADDR_BITS;

  // listing:count
  logic entered, left;
  logic known = 1'b0;
  logic [ADDR_BITS+1:0] held = '0;

  assign entered = in_valid && in_ready;
  assign left    = out_valid && out_ready;

  always_ff @(posedge clk) begin
    known <= !rst && held != left;
    if (rst) held <= '0;
    else held <= held + entered - left;
  end

  always_comb
    if (!rst) begin
      count_is_right : assert (count == held);
      nothing_invented : assert (!out_valid || held != 0);
      takes_if_room : assert (in_ready || held >= DEPTH);
      offers_what_it_has : assert (out_valid || !known);
    end
  // end:count

  // listing:follow
  logic following = 1'b0;
  logic [WIDTH-1:0] word;
  logic [ADDR_BITS+1:0] ahead;

  always_ff @(posedge clk)
    if (rst) following <= 1'b0;
    else if (!following) begin
      if (entered && choose) begin
        following <= 1'b1;
        word      <= in_data;
        ahead     <= held - left;
      end
    end else if (left) begin
      if (ahead == 0) following <= 1'b0;
      else ahead <= ahead - 1'b1;
    end

  always_comb
    if (!rst && following) begin
      still_inside : assert (ahead < held);
      right_word : assert (!out_valid || ahead != 0 || out_data == word);
      longest_way : cover (ahead == DEPTH - 1);
    end
  // end:follow

endmodule
