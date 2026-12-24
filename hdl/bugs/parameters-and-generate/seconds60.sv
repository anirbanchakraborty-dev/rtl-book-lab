module seconds60 (
    input  logic       clk,
    input  logic       rst,
    input  logic       tick,
    output logic [3:0] ones,
    output logic [2:0] tens,
    output logic       minute
);

  logic ten;

  mod_counter #(
      .MODULUS(10)
  ) ones_digit (
      .clk  (clk),
      .rst  (rst),
      .en   (tick),
      .count(ones),
      .last (ten)
  );

  mod_counter #(
      .MODULUS(6)
  ) tens_digit (
      .clk  (clk),
      .rst  (rst),
      .en   (ones == 4'd9),  // fault: counts without waiting for the tick
      .count(tens),
      .last (minute)
  );

endmodule
