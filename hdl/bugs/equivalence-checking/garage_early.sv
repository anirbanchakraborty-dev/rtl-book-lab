// Cars in a garage: full has a register of its own.
module garage_early (
    input  logic       clk,
    input  logic       rst,
    input  logic       enter,
    input  logic       leave,
    output logic [3:0] cars,
    output logic       full
);
  localparam logic [3:0] PLACES = 12;
  logic arrives, departs;

  assign arrives = enter && !full;
  assign departs = leave && cars != 0;

  // listing:full
  always_ff @(posedge clk) begin
    // The planted fault: a car that leaves in the same clock is forgotten.
    if (rst) full <= 1'b0;
    else if (arrives) full <= cars == PLACES - 1;
    else if (departs && !arrives) full <= 1'b0;
  end
  // end:full

  always_ff @(posedge clk) begin
    if (rst) cars <= '0;
    else if (arrives && !departs) cars <= cars + 1'b1;
    else if (departs && !arrives) cars <= cars - 1'b1;
  end
endmodule
