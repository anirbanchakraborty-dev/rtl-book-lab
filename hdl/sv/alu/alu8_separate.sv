module alu8_separate (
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

  logic [8:0] sum;
  logic [8:0] difference;

  assign sum        = {1'b0, a} + {1'b0, b};
  assign difference = {1'b0, a} - {1'b0, b};

  // listing:choose
  always_comb begin
    result   = 8'd0;
    carry    = 1'b0;
    overflow = 1'b0;
    case (op)
      OP_ADD: begin
        result   = sum[7:0];
        carry    = sum[8];
        overflow = (a[7] == b[7]) && (sum[7] != a[7]);
      end
      OP_SUB: begin
        result   = difference[7:0];
        carry    = !difference[8];
        overflow = (a[7] != b[7]) && (difference[7] != a[7]);
      end
      OP_AND:  result = a & b;
      OP_OR:   result = a | b;
      OP_XOR:  result = a ^ b;
      OP_SLL:  result = a << b[2:0];
      OP_SRL:  result = a >> b[2:0];
      OP_SRA:  result = $signed(a) >>> b[2:0];
      OP_SLT:  result = {7'd0, $signed(a) < $signed(b)};
      OP_SLTU: result = {7'd0, a < b};
      default: result = 8'd0;
    endcase
  end
  // end:choose

  assign zero     = (result == 8'd0);
  assign negative = result[7];

endmodule
