module multiplier_tb;
  localparam int WIDTH = 8;

  logic clk, rst;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [WIDTH-1:0] in_a, in_b;
  logic [2*WIDTH-1:0] out_product;

  int checked = 0;

  serial_multiplier #(.WIDTH(WIDTH)) dut (.*);

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  // listing:clocking
  clocking cb @(posedge clk);
    default input #1step output #2;
    output rst, in_valid, in_a, in_b, out_ready;
    input in_ready, out_valid, out_product;
  endclocking
  // end:clocking

  // listing:reset
  task automatic reset();
    cb.rst       <= 1'b1;
    cb.in_valid  <= 1'b0;
    cb.out_ready <= 1'b0;
    repeat (2) @(cb);
    cb.rst <= 1'b0;
    repeat (2) @(cb);
    assert (cb.in_ready === 1'b1 && cb.out_valid === 1'b0)
    else $error("not idle after a reset");
  endtask
  // end:reset

  // listing:multiply
  task automatic send(input logic [WIDTH-1:0] a, input logic [WIDTH-1:0] b);
    cb.in_valid <= 1'b1;
    cb.in_a     <= a;
    cb.in_b     <= b;
    do @(cb); while (!cb.in_ready);
    cb.in_valid <= 1'b0;
  endtask

  task automatic multiply(input logic [WIDTH-1:0] a, input logic [WIDTH-1:0] b, input int patience);
    logic [2*WIDTH-1:0] expected;
    expected = a * b;
    send(a, b);
    do @(cb); while (!cb.out_valid);
    assert (cb.out_product === expected)
    else $error("%0d x %0d gave %0d, expected %0d", a, b, cb.out_product, expected);
    repeat (patience) begin
      @(cb);
      assert (cb.out_valid === 1'b1 && cb.out_product === expected)
      else $error("the product of %0d x %0d did not wait", a, b);
      assert (cb.in_ready === 1'b0)
      else $error("a new pair is let in beside a waiting product");
    end
    cb.out_ready <= 1'b1;
    @(cb);
    cb.out_ready <= 1'b0;
    checked++;
  endtask
  // end:multiply

  // listing:story
  initial begin
    if ($test$plusargs("waves")) begin
      $dumpfile("multiplier_tb.vcd");
      $dumpvars;
    end
    reset();
    multiply(3, 5, 0);
    multiply(255, 255, 0);
    multiply(0, 200, 3);
    send(9, 9);
    reset();
    for (int i = 0; i < 200; i++) begin
      multiply(WIDTH'($urandom), WIDTH'($urandom), $urandom_range(3));
    end
    $display("pass: %0d products checked", checked);
    $finish;
  end

  initial begin
    #1ms;
    $fatal(1, "the test did not finish");
  end
  // end:story
endmodule
