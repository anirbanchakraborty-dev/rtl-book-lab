module utf8_length (
    input  logic [7:0] data,
    output logic [2:0] length
);

  // listing:case
  always_comb begin
    casez (data)
      8'b0???????: length = 3'd1;
      8'b110?????: length = 3'd2;
      8'b1110????: length = 3'd3;
      8'b11110???: length = 3'd4;
      default: length = 3'd0;
    endcase
  end
  // end:case

endmodule
