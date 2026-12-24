module add8 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic       cin,
    output logic [7:0] sum,
    output logic       cout,
    output logic       overflow
);

  logic [8:0] total;

  assign total    = {1'b0, a} + {1'b0, b} + {8'd0, cin};
  assign sum      = total[7:0];
  assign cout     = total[8];
  assign overflow = (a[7] == b[7]) && (sum[7] != a[7]);

endmodule
