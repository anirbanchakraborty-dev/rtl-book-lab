// Planted bug: A read takes a word in the setup phase already, and another one in the access phase.
module mailbox_side (
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    input  logic [ 3:0] paddr,
    input  logic [15:0] pwdata,
    output logic        pready,
    output logic [15:0] prdata,
    output logic        pslverr,

    output logic        put_valid,
    input  logic        put_ready,
    output logic [15:0] put_data,
    input  logic        take_valid,
    output logic        take_ready,
    input  logic [15:0] take_data
);

  // listing:side
  logic access, at_word, at_status, refused;

  assign access     = psel && penable;
  assign at_word    = paddr == 4'h0;
  assign at_status  = paddr == 4'h4;
  assign refused    = pwrite ? !(at_word && put_ready) : !(at_status || at_word && take_valid);

  assign pready     = 1'b1;
  assign pslverr    = access && refused;
  assign put_valid  = access && pwrite && at_word;
  assign put_data   = pwdata;
  assign take_ready = psel && !pwrite && at_word;

  always_comb begin
    prdata = '0;
    if (access && !pwrite) begin
      if (at_status) prdata = {14'b0, put_ready, take_valid};
      else if (!refused) prdata = take_data;
    end
  end
  // end:side

endmodule
