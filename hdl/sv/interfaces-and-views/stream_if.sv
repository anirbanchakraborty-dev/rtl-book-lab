// One link of a stream: a word, and the two signals of its handshake.
interface stream_if #(
    parameter int WIDTH = 8
);
  // listing:bundle
  logic             valid;
  logic             ready;
  logic [WIDTH-1:0] data;

  modport source(output valid, data, input ready);
  modport sink(input valid, data, output ready);
  modport monitor(input valid, data, ready);
  // end:bundle
endinterface
