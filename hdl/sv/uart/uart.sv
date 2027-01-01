// A transmitter and a receiver that share their ticks.
module uart (
    input  logic        clk,
    input  logic        rst,
    input  logic [15:0] divisor,
    input  logic        in_valid,
    output logic        in_ready,
    input  logic [ 7:0] in_data,
    output logic        busy,
    output logic        tx,
    input  logic        rx,
    output logic        out_valid,
    output logic [ 7:0] out_data,
    output logic        out_error
);

  logic tick;

  uart_ticks ticks (
      .clk,
      .rst,
      .divisor,
      .tick
  );

  uart_tx transmitter (
      .clk,
      .rst,
      .tick,
      .in_valid,
      .in_ready,
      .in_data,
      .busy,
      .tx
  );

  uart_rx receiver (
      .clk,
      .rst,
      .tick,
      .rx,
      .out_valid,
      .out_data,
      .out_error
  );

endmodule
