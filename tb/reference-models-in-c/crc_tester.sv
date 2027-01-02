// Feeds one CRC unit with random messages and compares it with its own model after every clock edge.
module crc_tester #(
    parameter int CYCLES = 2000
) (
    input  logic clk,
    input  logic rst,
    output logic done
);

  // listing:imports
  import "DPI-C" function int crc_new();
  import "DPI-C" function int crc_start(input int model);
  import "DPI-C" function int crc_byte(input int model, input int data);
  import "DPI-C" function int crc_value(input int model);
  // end:imports

  logic start, in_valid;
  logic [ 7:0] in_byte;
  logic [31:0] crc;

  crc32 dut (.*);

  // listing:compare
  int model;

  initial begin
    model = crc_new();
    done  = 0;
    {start, in_valid, in_byte} = '0;
    wait (!rst);
    repeat (CYCLES) begin
      @(negedge clk);
      start    = $urandom_range(9) == 0;
      in_valid = $urandom_range(3) != 0;
      in_byte  = 8'($urandom);
      if (start) void'(crc_start(model));
      if (in_valid) void'(crc_byte(model, int'(in_byte)));
      @(posedge clk);
      #1;
      if (crc !== crc_value(model)) begin
        $fatal(1, "crc is %h, the model has %h", crc, crc_value(model));
      end
    end
    done = 1;
  end
  // end:compare

endmodule
