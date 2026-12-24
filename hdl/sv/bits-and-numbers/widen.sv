module widen (
    input  logic [3:0] x,
    output logic [7:0] zero_ext,
    output logic [7:0] sign_ext
);

  assign zero_ext = {4'b0000, x};
  assign sign_ext = {{4{x[3]}}, x};

endmodule
