// The planted fault: the counter rests for one clock after each result and after a reset.
module ones_in_place (
    input  logic       clk,
    input  logic       rst,
    input  logic       in_valid,
    output logic       in_ready,
    input  logic [7:0] in_data,
    output logic       out_valid,
    input  logic       out_ready,
    output logic [3:0] out_data
);

  // listing:body
  logic [2:0] place;
  logic       rested;

  assign in_ready = place == 3'd7;

  always_ff @(posedge clk) begin
    if (rst) begin
      place     <= '0;
      rested    <= 1'b0;
      out_valid <= 1'b0;
      out_data  <= '0;
    end else if (out_valid) begin
      if (out_ready) begin
        out_valid <= 1'b0;
        out_data  <= '0;
        rested    <= 1'b0;
      end
    end else if (!rested) begin
      rested <= 1'b1;
    end else if (in_valid) begin
      place     <= place + 1'b1;
      out_valid <= in_ready;
      out_data  <= out_data + 4'(in_data[place]);
    end
  end
  // end:body

endmodule
