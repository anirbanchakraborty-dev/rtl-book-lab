// One AXI4-Lite port: gathers a write from two channels and shares the registers with the reads.
module axil_port (
    input  logic        clk,
    input  logic        rst,
    input  logic        awvalid,
    output logic        awready,
    input  logic [ 7:0] awaddr,
    input  logic        wvalid,
    output logic        wready,
    input  logic [31:0] wdata,
    input  logic [ 3:0] wstrb,
    output logic        bvalid,
    input  logic        bready,
    output logic [ 1:0] bresp,
    input  logic        arvalid,
    output logic        arready,
    input  logic [ 7:0] araddr,
    output logic        rvalid,
    input  logic        rready,
    output logic [31:0] rdata,
    output logic [ 1:0] rresp,
    // the registers
    output logic        writing,
    output logic        write,
    output logic [ 7:0] address,
    output logic [31:0] data,
    output logic [ 3:0] strobe,
    input  logic [31:0] value,
    input  logic        refused
);

  logic have_address, have_data, have_read;
  logic [7:0] write_address, read_address;
  logic can_write, can_read, reading;

  // listing:gather
  assign awready = !have_address;
  assign wready  = !have_data;
  assign arready = !have_read;

  always_ff @(posedge clk) begin
    if (rst) begin
      have_address <= 1'b0;
      have_data    <= 1'b0;
      have_read    <= 1'b0;
    end else begin
      if (awvalid && awready) have_address <= 1'b1;
      else if (writing) have_address <= 1'b0;
      if (wvalid && wready) have_data <= 1'b1;
      else if (writing) have_data <= 1'b0;
      if (arvalid && arready) have_read <= 1'b1;
      else if (reading) have_read <= 1'b0;
    end
    if (awvalid && awready) write_address <= awaddr;
    if (wvalid && wready) {strobe, data} <= {wstrb, wdata};
    if (arvalid && arready) read_address <= araddr;
  end
  // end:gather

  // listing:turns
  assign can_write = have_address && have_data && (!bvalid || bready);
  assign can_read  = have_read && (!rvalid || rready);
  assign writing   = can_write;  // no address is held in the next cycle, so a read can't wait long
  assign reading   = can_read && !can_write;
  // end:turns

  // listing:answers
  assign address = writing ? write_address : read_address;
  assign write   = writing && !refused;

  always_ff @(posedge clk) begin
    if (rst) bvalid <= 1'b0;
    else if (writing) bvalid <= 1'b1;
    else if (bready) bvalid <= 1'b0;
    if (writing) bresp <= {refused, 1'b0};

    if (rst) rvalid <= 1'b0;
    else if (reading) rvalid <= 1'b1;
    else if (rready) rvalid <= 1'b0;
    if (reading) {rresp, rdata} <= {refused, 1'b0, value};
  end
  // end:answers

endmodule
