module counter8 (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,
    output logic [7:0] count,
    output logic       carry
);

  logic low_carry;

  counter4 low (
      .clk  (clk),
      .rst  (rst),
      .en   (en),
      .count(count[3:0]),
      .carry(low_carry)
  );

  counter4 high (
      .clk  (clk),
      .rst  (rst),
      .en   (low_carry),
      .count(count[7:4]),
      .carry(carry)
  );

endmodule
