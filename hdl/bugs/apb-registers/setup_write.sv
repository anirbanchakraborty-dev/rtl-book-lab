// Planted fault: a write acts in the setup phase already, and again in the access phase.
module apb_port (
    input  logic        clk,
    input  logic        rst,
    input  logic        psel,
    input  logic        penable,
    input  logic        pwrite,
    output logic        pready,
    output logic [31:0] prdata,
    output logic        pslverr,
    output logic        write,
    output logic        read,
    input  logic [31:0] rdata,
    input  logic        refused
);

  logic access, captured;

  assign access  = psel && penable;
  assign pready  = pwrite || captured;
  assign pslverr = access && pready && refused;
  assign write   = psel && pwrite && !refused;
  assign read    = access && !pwrite && !captured && !refused;

  always_ff @(posedge clk) begin
    if (rst) begin
      captured <= 1'b0;
      prdata   <= '0;
    end else begin
      captured <= access && !pwrite && !captured;
      if (access && !pwrite && !captured) prdata <= refused ? '0 : rdata;
    end
  end

endmodule
