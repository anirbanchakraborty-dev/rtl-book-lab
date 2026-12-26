module containers_tb;

  // listing:queue
  task automatic queues();
    logic [7:0] line  [$];
    logic [7:0] first;

    line.push_back(8'h10);
    line.push_back(8'h20);
    line.push_back(8'h30);
    $display("%0d wait: %p, the last is %h", line.size(), line, line[$]);

    first = line.pop_front();
    $display("%h has left: %p", first, line);

    line.push_front(8'h05);
    line.insert(1, 8'h15);
    line.delete(2);
    $display("changed: %p", line);
    assert (first == 8'h10 && line == '{8'h05, 8'h15, 8'h30})
    else $error("the queue does not hold what it should");
  endtask
  // end:queue

  // listing:dynamic
  task automatic dynamic_arrays();
    logic [7:0] packet[];

    packet = new[4];
    foreach (packet[i]) packet[i] = 8'(i * i);
    packet = new[6] (packet);
    packet[5] = 8'hff;
    $display("%0d bytes: %p", packet.size(), packet);
    $display("sum in 8 bits: %0d, in 32 bits: %0d", packet.sum(), packet.sum() with (int'(item)));
    assert (packet.sum() with (int'(item)) == 269)
    else $error("the bytes were not kept");
  endtask
  // end:dynamic

  // listing:associative
  task automatic associative_arrays();
    logic [7:0] memory[logic [31:0]];
    int stock[string];

    memory[32'h0000_0010] = 8'h11;
    memory[32'hffff_0000] = 8'h22;
    $display("%0d bytes are stored", memory.num());
    assert (memory.exists(32'h10) && !memory.exists(32'h14))
    else $error("the wrong addresses are stored");

    stock["pear"]  = 4;
    stock["apple"] = 7;
    stock["pear"]++;
    foreach (stock[name]) $display("%s: %0d", name, stock[name]);
    assert (stock.num() == 2 && stock["pear"] == 5)
    else $error("the stock is wrong");
  endtask
  // end:associative

  // listing:search
  task automatic searches();
    int numbers[$] = '{4, 9, 2, 9, 7};
    int above[$], places[$];

    above  = numbers.find with (item > 5);
    places = numbers.find_first_index with (item == 9);
    numbers.sort();
    $display("above: %p, first 9 at %0d, sorted: %p", above, places[0], numbers);
    assert (above.size() == 3 && places[0] == 1 && numbers[0] == 2)
    else $error("a search went wrong");
  endtask
  // end:search

  initial begin
    queues();
    dynamic_arrays();
    associative_arrays();
    searches();
    $display("pass: the containers behave as described");
    $finish;
  end
endmodule
