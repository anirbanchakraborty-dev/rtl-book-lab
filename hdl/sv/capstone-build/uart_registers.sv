// The register map of the UART: what each address holds, and what a write or a read does.
module uart_registers (
    input  logic        clk,
    input  logic        rst,
    input  logic        write,
    input  logic        read,
    input  logic [ 7:0] address,
    input  logic        pwrite,
    input  logic [31:0] wdata,
    input  logic [ 3:0] strobe,
    output logic [31:0] rdata,
    output logic        refused,
    output logic [15:0] divisor,
    output logic        send_valid,
    input  logic        send_ready,
    output logic [ 7:0] send_data,
    input  logic [ 4:0] to_send,
    input  logic        busy,
    input  logic        received_valid,
    output logic        received_ready,
    input  logic [ 8:0] received_data,
    input  logic [ 4:0] received,
    input  logic        overrun,
    output logic        irq
);

  localparam logic [7:0] CONTROL = 8'h00;
  localparam logic [7:0] SPEED = 8'h04;
  localparam logic [7:0] STATUS = 8'h08;
  localparam logic [7:0] DATA = 8'h0c;
  localparam logic [7:0] IDENT = 8'h10;

  logic [2:0] irq_enable, events;
  logic lost;

  // listing:map
  assign events = {lost, to_send == '0, received_valid};

  always_comb begin
    rdata   = '0;
    refused = 1'b0;
    case (address)
      CONTROL: rdata[2:0] = irq_enable;
      SPEED:   rdata[15:0] = divisor;
      STATUS: begin
        rdata[2:0]   = events;
        rdata[3]     = busy;
        rdata[12:8]  = received;
        rdata[20:16] = to_send;
      end
      DATA: begin
        if (received_valid) rdata[9:0] = {1'b1, received_data};
        refused = pwrite && !send_ready;
      end
      IDENT: begin
        rdata   = 32'h5541_5254;
        refused = pwrite;
      end
      default: refused = 1'b1;
    endcase
  end
  // end:map

  // listing:data
  assign send_valid     = write && address == DATA && strobe[0];
  assign send_data      = wdata[7:0];
  assign received_ready = read && address == DATA;
  // end:data

  // listing:writes
  always_ff @(posedge clk) begin
    if (rst) begin
      irq_enable <= '0;
      divisor    <= 16'd27;
      lost       <= 1'b0;
    end else begin
      if (write && address == CONTROL && strobe[0]) irq_enable <= wdata[2:0];
      if (write && address == SPEED && strobe[0]) divisor[7:0] <= wdata[7:0];
      if (write && address == SPEED && strobe[1]) divisor[15:8] <= wdata[15:8];

      if (write && address == STATUS && strobe[0] && wdata[2]) lost <= 1'b0;
      if (overrun) lost <= 1'b1;
    end
  end

  assign irq = (irq_enable & events) != '0;
  // end:writes

endmodule
