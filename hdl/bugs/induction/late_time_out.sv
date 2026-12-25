// Counts the ones of a word, one bit in each clock.
module serial_ones (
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
  logic [5:0] waited;

  assign in_ready = !busy && !out_valid;

  // listing:body
  always_ff @(posedge clk) begin
    if (rst) begin
      busy      <= 1'b0;
      out_valid <= 1'b0;
      place     <= '0;
      rest      <= '0;
      out_data  <= '0;
      waited    <= '0;
    end else if (in_valid && in_ready) begin
      busy     <= 1'b1;
      place    <= '0;
      rest     <= in_data;
      out_data <= '0;
    end else if (busy) begin
      place    <= place + 1'b1;
      rest     <= rest >> 1;
      out_data <= out_data + 4'(rest[0]);
      if (place == 3'd7) begin
        busy      <= 1'b0;
        out_valid <= 1'b1;
      end
      // listing:fault
      // The planted fault: a result that has waited for sixty-four clocks is thrown away.
    end else if (out_valid) begin
      waited <= waited + 1'b1;
      if (out_ready || waited == 6'd63) begin
        out_valid <= 1'b0;
        waited    <= '0;
      end
      // end:fault
    end
  end
  // end:body

endmodule
