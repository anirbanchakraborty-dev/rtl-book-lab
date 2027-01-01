// Planted bug: the lock answers as soon as a digit is wrong, so the time of the answer tells which one.
module lock (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] code,   // the secret, four digits of four bits
    input  logic        start,
    input  logic [15:0] guess,
    output logic        busy,
    output logic        done,
    output logic        opened
);

  // listing:body
  logic [15:0] tried;
  logic [1:0] digit;
  logic wrong, differs;

  assign differs = tried[4*digit+:4] != code[4*digit+:4];

  always_ff @(posedge clk) begin
    done <= 1'b0;
    opened <= 1'b0;
    if (rst) begin
      busy <= 1'b0;
      digit <= '0;
      wrong <= 1'b0;
      tried <= '0;
    end else if (!busy) begin
      if (start) begin
        busy <= 1'b1;
        digit <= '0;
        wrong <= 1'b0;
        tried <= guess;
      end
    end else begin
      wrong <= wrong || differs;
      digit <= digit + 1'b1;
      if (digit == 2'd3 || differs) begin
        busy <= 1'b0;
        done <= 1'b1;
        opened <= !(wrong || differs);
      end
    end
  end
  // end:body

endmodule
