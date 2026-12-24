// Two outputs meet on eight lines. Each of them can let go of the lines.
module two_answers (
    input  logic [1:0] drive,
    input  logic [7:0] first,
    input  logic [7:0] second,
    output wire  [7:0] line
);

  // listing:body
  assign line = drive[0] ? first : 8'bzzzzzzzz;
  assign line = drive[1] ? second : 8'bzzzzzzzz;
  // end:body

endmodule
