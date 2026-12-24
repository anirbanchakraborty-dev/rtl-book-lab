module add8 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic       cin,
    output logic [7:0] sum,
    output logic       cout,
    output logic       overflow
);

  assign sum      = a + b + {7'd0, cin};
  assign cout     = sum < a;
  assign overflow = (a[7] == b[7]) && (sum[7] != a[7]);

endmodule
