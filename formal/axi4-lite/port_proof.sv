// The port between five channels and any register block: `value` and `refused` may be anything.
module port_proof (
    input logic        clk,
    input logic        rst,
    input logic        awvalid,
    input logic [ 7:0] awaddr,
    input logic        wvalid,
    input logic [31:0] wdata,
    input logic [ 3:0] wstrb,
    input logic        bready,
    input logic        arvalid,
    input logic [ 7:0] araddr,
    input logic        rready,
    input logic [31:0] value,
    input logic        refused
);

  logic awready, wready, bvalid, arready, rvalid, writing, write;
  logic [ 1:0] bresp, rresp;
  logic [31:0] rdata, data;
  logic [ 7:0] address;
  logic [ 3:0] strobe;

  logic started = 1'b0;
  always_ff @(posedge clk) started <= 1'b1;
  always_comb assume (started || rst);

  axil_port dut (.*);

  // listing:channels
  axil_channel #(8, 1'b0) aw (clk, rst, awvalid, awready, awaddr);
  axil_channel #(36, 1'b0) w (clk, rst, wvalid, wready, {wstrb, wdata});
  axil_channel #(2, 1'b1) b (clk, rst, bvalid, bready, bresp);
  axil_channel #(8, 1'b0) ar (clk, rst, arvalid, arready, araddr);
  axil_channel #(34, 1'b1) r (clk, rst, rvalid, rready, {rresp, rdata});
  // end:channels

  // listing:count
  logic [1:0] addresses, datas, reads;  // taken from the channel, and not answered yet
  logic [7:0] last_awaddr, last_araddr;
  logic [35:0] last_write;

  always_ff @(posedge clk) begin
    addresses <= addresses + 2'(awvalid && awready) - 2'(bvalid && bready);
    datas     <= datas + 2'(wvalid && wready) - 2'(bvalid && bready);
    reads     <= reads + 2'(arvalid && arready) - 2'(rvalid && rready);
    if (rst) {addresses, datas, reads} <= '0;
    if (awvalid && awready) last_awaddr <= awaddr;
    if (wvalid && wready) last_write <= {wstrb, wdata};
    if (arvalid && arready) last_araddr <= araddr;
  end

  wire write_complete = addresses > 2'(bvalid) && datas > 2'(bvalid);
  wire write_possible = write_complete && (!bvalid || bready);
  wire read_possible = reads > 2'(rvalid) && (!rvalid || rready);
  wire read_turn = read_possible && !writing;
  // end:count

  logic was_writing = 1'b0, was_reading = 1'b0, write_passed = 1'b0, read_passed = 1'b0;
  logic was_refused;
  logic [31:0] was_value;
  always_ff @(posedge clk) begin
    was_writing  <= !rst && writing;
    was_reading  <= !rst && read_turn;
    write_passed <= !rst && write_possible && !writing;
    read_passed  <= !rst && read_possible && writing;
    was_refused  <= refused;
    was_value    <= value;
  end

  // listing:rules
  wire never_too_many = started && !rst ? addresses <= 2 && datas <= 2 && reads <= 2 : 1'b1;
  wire answer_has_request = rst || ((!bvalid || (addresses != 0 && datas != 0)) && (!rvalid || reads != 0));
  wire write_is_right = rst || !writing
      || (write_possible && address == last_awaddr && {strobe, data} == last_write);
  wire read_is_right = rst || !read_turn || address == last_araddr;
  wire write_answered = !was_writing || (bvalid && bresp == {was_refused, 1'b0});
  wire read_answered = !was_reading || (rvalid && rresp == {was_refused, 1'b0} && rdata == was_value);
  wire only_allowed_writes = write == (writing && !refused);
  wire write_gets_a_turn = rst || !write_passed || !write_possible || writing;
  wire read_gets_a_turn = rst || !read_passed || !read_possible || !writing;
  // end:rules

  always_comb begin
    assert (never_too_many);
    assert (answer_has_request);
    assert (write_is_right);
    assert (read_is_right);
    assert (write_answered);
    assert (read_answered);
    assert (only_allowed_writes);
    assert (write_gets_a_turn);
    assert (read_gets_a_turn);
  end

endmodule
