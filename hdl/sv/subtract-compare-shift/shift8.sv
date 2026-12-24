module shift8 (
    input  logic [7:0] data,
    input  logic [2:0] amount,
    input  logic       right,
    input  logic       arithmetic,
    output logic [7:0] result
);

  always_comb begin
    if (!right)          result = data << amount;
    else if (arithmetic) result = $signed(data) >>> amount;
    else                 result = data >> amount;
  end

endmodule
