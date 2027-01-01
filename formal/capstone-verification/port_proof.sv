// The register side of the UART, with the queues and the line left open.
// Every input that they would drive may take any value in any cycle.
module port_proof (
    input logic        clk,
    input logic        rst,
    input logic        psel,
    input logic        penable,
    input logic        pwrite,
    input logic [ 7:0] paddr,
    input logic [31:0] pwdata,
    input logic [ 3:0] pstrb,
    input logic        send_ready,
    input logic [ 4:0] to_send,
    input logic        busy,
    input logic        received_valid,
    input logic [ 8:0] received_data,
    input logic [ 4:0] received,
    input logic        overrun
);

  logic pready, pslverr, write, read, refused, send_valid, received_ready, irq;
  logic [31:0] prdata, rdata;
  logic [15:0] divisor;
  logic [ 7:0] send_data;

  apb_port bus_side (.*);
  uart_registers registers (
      .*,
      .address(paddr),
      .wdata  (pwdata),
      .strobe (pstrb)
  );
  apb_contract contract (.*);

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb if (!started) assume (rst);

  // listing:copies
  wire finished = !rst && psel && penable && pready;
  wire at_data = paddr == 8'h0c;
  wire stores = finished && pwrite && at_data && pstrb[0] && !pslverr;
  wire takes = !rst && received_ready && received_valid;
  wire clears = finished && pwrite && paddr == 8'h08 && pstrb[0] && pwdata[2];

  logic taken, missed;
  logic [8:0] byte_taken;
  logic [2:0] enabled;

  always_ff @(posedge clk) begin
    if (takes) byte_taken <= received_data;
    if (rst) begin
      taken   <= 1'b0;
      missed  <= 1'b0;
      enabled <= '0;
    end else begin
      taken  <= !finished && (taken || takes);
      missed <= overrun || (missed && !clears);
      if (finished && pwrite && paddr == 8'h00 && pstrb[0]) enabled <= pwdata[2:0];
    end
  end
  // end:copies

  // listing:rules
  wire only_data_takes = !takes || (psel && penable && !pwrite && at_data);
  wire one_byte_per_read = !takes || !taken;
  wire the_byte_is_the_answer = !(finished && !pwrite && at_data)
      || prdata == (taken ? {22'b0, 1'b1, byte_taken} : 32'b0);
  wire stored_or_refused = rst || (send_valid && send_ready) == stores;
  wire the_right_byte = !stores || send_data == pwdata[7:0];
  wire a_loss_is_kept = rst || irq == |(enabled & {missed, to_send == '0, received_valid});
  // end:rules

  always_comb
    if (started) begin
      assert (only_data_takes);
      assert (one_byte_per_read);
      assert (the_byte_is_the_answer);
      assert (stored_or_refused);
      assert (the_right_byte);
      assert (a_loss_is_kept);
    end

endmodule
