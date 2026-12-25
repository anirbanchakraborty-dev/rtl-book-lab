module classes_tb;
  import multiplications::*;

  localparam int WIDTH = 8;

  logic clk, rst;
  logic in_valid, in_ready, out_valid, out_ready;
  logic [WIDTH-1:0] in_a, in_b;
  logic [2*WIDTH-1:0] out_product;

  int checked = 0;
  int waited = 0;

  serial_multiplier #(.WIDTH(WIDTH)) dut (.*);

  initial begin
    clk = 1'b0;
    forever #5 clk = !clk;
  end

  clocking cb @(posedge clk);
    default input #1step output #2;
    output rst, in_valid, in_a, in_b, out_ready;
    input in_ready, out_valid, out_product;
  endclocking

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

  task automatic send(input logic [WIDTH-1:0] a, input logic [WIDTH-1:0] b);
    cb.in_valid <= 1'b1;
    cb.in_a     <= a;
    cb.in_b     <= b;
    do @(cb); while (!cb.in_ready);
    cb.in_valid <= 1'b0;
  endtask

  // listing:run
  task automatic run(input multiplication item);
    send(item.a, item.b);
    do @(cb); while (!cb.out_valid);
    assert (cb.out_product === item.expected())
    else $error("%s: gave %0d, expected %0d", item.text(), cb.out_product, item.expected());
    repeat (item.patience()) begin
      @(cb);
      assert (cb.out_valid === 1'b1 && cb.out_product === item.expected())
      else $error("%s: the product did not wait", item.text());
      assert (cb.in_ready === 1'b0)
      else $error("%s: a new pair is let in beside a waiting product", item.text());
      waited++;
    end
    cb.out_ready <= 1'b1;
    @(cb);
    cb.out_ready <= 1'b0;
    checked++;
  endtask
  // end:run

  // listing:pick
  function automatic multiplication pick();
    multiplication plain;
    slow_multiplication slow;
    if ($urandom_range(1) == 0) begin
      plain = new(8'($urandom), 8'($urandom));
      return plain;
    end
    slow = new(8'($urandom), 8'($urandom), $urandom_range(3, 1));
    return slow;
  endfunction
  // end:pick

  // listing:story
  initial begin
    multiplication corners[3];
    slow_multiplication slow;

    if ($test$plusargs("waves")) begin
      $dumpfile("classes_tb.vcd");
      $dumpvars;
    end

    corners[0] = new(3, 5);
    corners[1] = new(255, 255);
    slow = new(0, 200, 3);
    corners[2] = slow;

    reset();
    foreach (corners[i]) run(corners[i]);
    send(9, 9);
    reset();
    repeat (200) run(pick());

    assert (waited > 0)
    else $error("no product was left waiting");
    $display("pass: %0d products checked, %0d clocks of waiting", checked, waited);
    $finish;
  end

  initial begin
    #1ms;
    $fatal(1, "the test did not finish");
  end
  // end:story
endmodule
