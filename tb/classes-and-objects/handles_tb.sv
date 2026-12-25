module handles_tb;
  import multiplications::*;

  // listing:handles
  task automatic handles();
    multiplication first, second, third;

    first = new(3, 5);
    second = first;
    third = first.copy();
    second.b = 6;

    $display("first:  %s", first.text());
    $display("second: %s", second.text());
    $display("third:  %s", third.text());
    assert (first == second && first != third)
    else $error("first and second must be one object, and third another");
    assert (first.expected() === 18 && third.expected() === 15)
    else $error("a change to one object has reached another");
    assert (multiplication::made == 2)
    else $error("%0d objects were made, expected 2", multiplication::made);
  endtask
  // end:handles

  // listing:kinds
  task automatic kinds();
    slow_multiplication slow, back;
    multiplication item;

    slow = new(0, 200, 3);
    item = slow;
    $display("item:   %s", item.text());
    assert (item.patience() == 3)
    else $error("the handle decided, not the object");
    assert ($cast(back, item) && back.clocks == 3)
    else $error("the object is not a slow_multiplication");

    item = new(7, 7);
    assert (!$cast(back, item))
    else $error("a plain multiplication passed for a slow one");
  endtask
  // end:kinds

  initial begin
    handles();
    kinds();
    $display("pass: handles and objects behave as described");
    $finish;
  end
endmodule
