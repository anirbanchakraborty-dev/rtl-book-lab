// The handshakes of all inputs, side by side and sampled at the same moment.
interface turns_if (
    input logic clk,
    input logic rst,
    input logic [3:0] valid,
    input logic [3:0] ready
);
  clocking watch @(posedge clk);
    default input #1step;
    input valid, ready;
  endclocking
endinterface
