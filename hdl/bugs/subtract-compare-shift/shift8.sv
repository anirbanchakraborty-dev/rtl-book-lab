module shift8 (
    input  logic [7:0] data,
    input  logic [2:0] amount,
    input  logic       right,
    input  logic       arithmetic,
    output logic [7:0] result
);

  assign result = !right     ? data << amount :
                  arithmetic ? $signed(data) >>> amount :
                               data >> amount;

endmodule
