module sender (
    input  logic       clk,
    input  logic       rst,
    input  logic       start,
    input  logic [7:0] data,
    output logic       sout,
    output logic       busy
);

  logic load, last;
  logic [2:0] count;

  send_fsm control (
      .clk  (clk),
      .rst  (rst),
      .start(start),
      .last (last),
      .load (load),
      .busy (busy)
  );

  send8 datapath (
      .clk (clk),
      .load(load),
      .data(data),
      .sout(sout)
  );

  always_ff @(posedge clk) begin
    if (load) count <= 3'd0;
    else count <= count + 3'd1;
  end

  assign last = (count == 3'd7);

endmodule
