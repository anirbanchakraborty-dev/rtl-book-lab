// Two programs send each other words, each over an APB bus of its own.
module apb_mailbox (
    input  logic        clk,
    input  logic        rst,

    input  logic        a_psel,
    input  logic        a_penable,
    input  logic        a_pwrite,
    input  logic [ 3:0] a_paddr,
    input  logic [15:0] a_pwdata,
    output logic        a_pready,
    output logic [15:0] a_prdata,
    output logic        a_pslverr,

    input  logic        b_psel,
    input  logic        b_penable,
    input  logic        b_pwrite,
    input  logic [ 3:0] b_paddr,
    input  logic [15:0] b_pwdata,
    output logic        b_pready,
    output logic [15:0] b_prdata,
    output logic        b_pslverr
);

  logic a_to_b_in_valid, a_to_b_in_ready, a_to_b_out_valid, a_to_b_out_ready;
  logic [15:0] a_to_b_in_data, a_to_b_out_data;
  logic b_to_a_in_valid, b_to_a_in_ready, b_to_a_out_valid, b_to_a_out_ready;
  logic [15:0] b_to_a_in_data, b_to_a_out_data;

  mailbox_side side_a (
      .psel       (a_psel),
      .penable    (a_penable),
      .pwrite     (a_pwrite),
      .paddr      (a_paddr),
      .pwdata     (a_pwdata),
      .pready     (a_pready),
      .prdata     (a_prdata),
      .pslverr    (a_pslverr),
      .put_valid  (a_to_b_in_valid),
      .put_ready  (a_to_b_in_ready),
      .put_data   (a_to_b_in_data),
      .take_valid (b_to_a_out_valid),
      .take_ready (b_to_a_out_ready),
      .take_data  (b_to_a_out_data)
  );

  mailbox_side side_b (
      .psel       (b_psel),
      .penable    (b_penable),
      .pwrite     (b_pwrite),
      .paddr      (b_paddr),
      .pwdata     (b_pwdata),
      .pready     (b_pready),
      .prdata     (b_prdata),
      .pslverr    (b_pslverr),
      .put_valid  (b_to_a_in_valid),
      .put_ready  (b_to_a_in_ready),
      .put_data   (b_to_a_in_data),
      .take_valid (a_to_b_out_valid),
      .take_ready (a_to_b_out_ready),
      .take_data  (a_to_b_out_data)
  );

  fifo #(
      .ADDR_BITS(3),
      .WIDTH    (16)
  ) box_a_to_b (
      .clk      (clk),
      .rst      (rst),
      .in_valid (a_to_b_in_valid),
      .in_ready (a_to_b_in_ready),
      .in_data  (a_to_b_in_data),
      .out_valid(a_to_b_out_valid),
      .out_ready(a_to_b_out_ready),
      .out_data (a_to_b_out_data),
      .count    ()
  );

  fifo #(
      .ADDR_BITS(3),
      .WIDTH    (16)
  ) box_b_to_a (
      .clk      (clk),
      .rst      (rst),
      .in_valid (b_to_a_in_valid),
      .in_ready (b_to_a_in_ready),
      .in_data  (b_to_a_in_data),
      .out_valid(b_to_a_out_valid),
      .out_ready(b_to_a_out_ready),
      .out_data (b_to_a_out_data),
      .count    ()
  );

endmodule
