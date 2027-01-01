// Planted bug: a byte that arrives in the same cycle as a read is not stored, and nobody is told.
module apb_uart (
    input  logic        clk,
    input  logic        rst,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [ 7:0] paddr,
    input  logic [31:0] pwdata,
    input  logic [ 3:0] pstrb,
    output logic        pready,
    output logic [31:0] prdata,
    output logic        pslverr,
    output logic        irq,
    output logic        tx,
    input  logic        rx
);

  logic write, read, refused;
  logic [31:0] rdata;
  logic [15:0] divisor;
  logic send_valid, send_ready, next_valid, next_ready, busy;
  logic [7:0] send_data, next_data;
  logic arrived, arrived_error, arrived_ready, received_valid, received_ready;
  logic [7:0] arrived_data;
  logic [8:0] received_data;
  logic [4:0] to_send, received;

  apb_port bus_side (
      .clk,
      .rst,
      .psel,
      .penable,
      .pwrite,
      .pready,
      .prdata,
      .pslverr,
      .write,
      .read,
      .rdata,
      .refused
  );

  uart_registers registers (
      .clk,
      .rst,
      .write,
      .read,
      .address(paddr),
      .pwrite,
      .wdata  (pwdata),
      .strobe (pstrb),
      .rdata,
      .refused,
      .divisor,
      .send_valid,
      .send_ready,
      .send_data,
      .to_send,
      .busy,
      .received_valid,
      .received_ready,
      .received_data,
      .received,
      .overrun(arrived && !arrived_ready),
      .irq
  );

  fifo #(
      .ADDR_BITS(4),
      .WIDTH    (8)
  ) send_queue (
      .clk,
      .rst,
      .in_valid (send_valid),
      .in_ready (send_ready),
      .in_data  (send_data),
      .out_valid(next_valid),
      .out_ready(next_ready),
      .out_data (next_data),
      .count    (to_send)
  );

  uart line_side (
      .clk,
      .rst,
      .divisor,
      .in_valid (next_valid),
      .in_ready (next_ready),
      .in_data  (next_data),
      .busy,
      .tx,
      .rx,
      .out_valid(arrived),
      .out_data (arrived_data),
      .out_error(arrived_error)
  );

  fifo #(
      .ADDR_BITS(4),
      .WIDTH    (9)
  ) receive_queue (
      .clk,
      .rst,
      .in_valid (arrived && !(received_ready && received_valid)),
      .in_ready (arrived_ready),
      .in_data  ({arrived_error, arrived_data}),
      .out_valid(received_valid),
      .out_ready(received_ready),
      .out_data (received_data),
      .count    (received)
  );

endmodule
