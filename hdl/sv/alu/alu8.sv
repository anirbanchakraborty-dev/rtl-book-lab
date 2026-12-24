module alu8 (
    input  logic [3:0] op,
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [7:0] result,
    output logic       zero,
    output logic       negative,
    output logic       carry,
    output logic       overflow
);

  // listing:codes
  localparam logic [3:0] OP_ADD  = 4'd0;
  localparam logic [3:0] OP_SUB  = 4'd1;
  localparam logic [3:0] OP_AND  = 4'd2;
  localparam logic [3:0] OP_OR   = 4'd3;
  localparam logic [3:0] OP_XOR  = 4'd4;
  localparam logic [3:0] OP_SLL  = 4'd5;
  localparam logic [3:0] OP_SRL  = 4'd6;
  localparam logic [3:0] OP_SRA  = 4'd7;
  localparam logic [3:0] OP_SLT  = 4'd8;
  localparam logic [3:0] OP_SLTU = 4'd9;
  // end:codes

  // listing:adder
  logic       subtract;
  logic [7:0] operand;
  logic [8:0] total;
  logic       overflowed;

  assign subtract   = (op != OP_ADD);
  assign operand    = subtract ? ~b : b;
  assign total      = {1'b0, a} + {1'b0, operand} + {8'd0, subtract};
  assign overflowed = (a[7] == operand[7]) && (total[7] != a[7]);
  // end:adder

  // listing:choose
  always_comb begin
    result   = 8'd0;
    carry    = 1'b0;
    overflow = 1'b0;
    case (op)
      OP_ADD, OP_SUB: begin
        result   = total[7:0];
        carry    = total[8];
        overflow = overflowed;
      end
      OP_AND:  result = a & b;
      OP_OR:   result = a | b;
      OP_XOR:  result = a ^ b;
      OP_SLL:  result = a << b[2:0];
      OP_SRL:  result = a >> b[2:0];
      OP_SRA:  result = $signed(a) >>> b[2:0];
      OP_SLT:  result = {7'd0, total[7] ^ overflowed};
      OP_SLTU: result = {7'd0, !total[8]};
      default: result = 8'd0;
    endcase
  end
  // end:choose

  assign zero     = (result == 8'd0);
  assign negative = result[7];

endmodule
