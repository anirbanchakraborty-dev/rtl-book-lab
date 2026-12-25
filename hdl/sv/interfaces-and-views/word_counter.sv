// Counts the words that cross a link, without touching the link.
module word_counter (
    input  logic                   clk,
    input  logic                   rst,
           stream_if.monitor       link,
    output logic             [7:0] count
);
  always_ff @(posedge clk) begin
    if (rst) count <= '0;
    else if (link.valid && link.ready) count <= count + 1'b1;
  end
endmodule
