// Two 8-bit registers on a one-cycle bus: CTRL at address 0, DATA at address 1.
module regfile (
    input  logic       clk,
    input  logic       rst,
    input  logic       valid,
    input  logic       write,
    input  logic       addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata
);
  logic [7:0] ctrl, data;

  always_ff @(posedge clk) begin
    if (rst) begin
      ctrl <= 8'h00;
      data <= 8'h00;
    end else if (valid && write) begin
      if (addr == 1'b0) ctrl <= wdata;
      else data <= wdata;
    end
  end

  assign rdata = addr ? data : ctrl;
endmodule
