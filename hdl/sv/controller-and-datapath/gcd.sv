module gcd (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    input  logic [7:0] a_in,
    input  logic [7:0] b_in,
    output logic [7:0] result,
    output logic       done
);

  logic load, swap, subtract;
  logic a_less, b_zero;

  gcd_control control (
      .clk     (clk),
      .rst     (rst),
      .start   (start),
      .a_less  (a_less),
      .b_zero  (b_zero),
      .load    (load),
      .swap    (swap),
      .subtract(subtract),
      .done    (done)
  );

  gcd_datapath datapath (
      .clk     (clk),
      .load    (load),
      .swap    (swap),
      .subtract(subtract),
      .a_in    (a_in),
      .b_in    (b_in),
      .a       (result),
      .a_less  (a_less),
      .b_zero  (b_zero)
  );

endmodule
