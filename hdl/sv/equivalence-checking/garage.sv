// Cars in a garage: full is worked out from the count.
module garage (
    input  logic       clk,
    input  logic       rst,
    input  logic       enter,
    input  logic       leave,
    output logic [3:0] cars,
    output logic       full
);
  localparam logic [3:0] PLACES = 12;
  logic arrives, departs;

  // listing:full
  assign full = cars == PLACES;
  // end:full
  assign arrives = enter && !full;
  assign departs = leave && cars != 0;

  always_ff @(posedge clk) begin
    if (rst) cars <= '0;
    else if (arrives && !departs) cars <= cars + 1'b1;
    else if (departs && !arrives) cars <= cars - 1'b1;
  end
endmodule
