module shift8_stages (
    input  logic [7:0] data,
    input  logic [2:0] amount,
    input  logic       right,
    input  logic       arithmetic,
    output logic [7:0] result
);

  logic       fill;
  logic [7:0] start, by1, by2, by4;

  assign fill = right && arithmetic && data[7];

  // A left shift is a right shift of the reversed bits.
  always_comb begin
    for (int i = 0; i < 8; i++) start[i] = right ? data[i] : data[7-i];
  end

  assign by1 = amount[0] ? {fill, start[7:1]}    : start;
  assign by2 = amount[1] ? {{2{fill}}, by1[7:2]} : by1;
  assign by4 = amount[2] ? {{4{fill}}, by2[7:4]} : by2;

  always_comb begin
    for (int i = 0; i < 8; i++) result[i] = right ? by4[i] : by4[7-i];
  end

endmodule
