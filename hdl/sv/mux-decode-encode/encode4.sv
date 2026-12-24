module encode4 (
    input  logic [3:0] req,
    output logic [1:0] code,
    output logic       valid
);

  always_comb begin
    code  = 2'd0;
    valid = 1'b1;
    if (req[3]) code = 2'd3;
    else if (req[2]) code = 2'd2;
    else if (req[1]) code = 2'd1;
    else if (req[0]) code = 2'd0;
    else valid = 1'b0;
  end

endmodule
