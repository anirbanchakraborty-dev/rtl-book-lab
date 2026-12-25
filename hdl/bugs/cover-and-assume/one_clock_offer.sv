// Counts the ones of a word. It reads the word first and says that it has taken it one clock later.
module late_ones (
    input  logic       clk,
    input  logic       rst,
    input  logic       in_valid,
    output logic       in_ready,
    input  logic [7:0] in_data,
    output logic       out_valid,
    input  logic       out_ready,
    output logic [3:0] out_data
);

  logic       busy;
  logic [2:0] place;
  logic [7:0] rest;

  always_ff @(posedge clk) begin
    in_ready <= 1'b0;
    if (rst) begin
      busy      <= 1'b0;
      out_valid <= 1'b0;
    end else if (busy) begin
      out_data <= out_data + 4'(rest[0]);
      rest     <= rest >> 1;
      place    <= place + 1'b1;
      if (place == 3'd7) begin
        busy      <= 1'b0;
        out_valid <= 1'b1;
      end
    end else if (out_valid) begin
      // listing:fault
      // The planted fault: the result is offered for one clock, taken or not.
      out_valid <= 1'b0;
      // end:fault
    end else if (in_valid) begin
      in_ready <= 1'b1;
      busy     <= 1'b1;
      rest     <= in_data;
      place    <= '0;
      out_data <= '0;
    end
  end

endmodule
