module processes_tb;
  int finished;

  // listing:work
  task automatic work(input string name, input int delay);
    #(delay * 1ns);
    $display("%0t: %s is done", $time, name);
    finished++;
  endtask
  // end:work

  // listing:fork
  task automatic three_joins();
    fork
      work("wash", 30);
      work("dry", 10);
    join
    $display("%0t: after join", $time);
    assert (finished == 2)
    else $error("join did not wait for both");

    fork
      work("wash", 30);
      work("dry", 10);
    join_any
    $display("%0t: after join_any", $time);
    assert (finished == 3)
    else $error("join_any did not wait for exactly one");
    wait fork;

    fork
      work("wash", 30);
      work("dry", 10);
    join_none
    $display("%0t: after join_none", $time);
    assert (finished == 4)
    else $error("join_none waited");
    wait fork;
  endtask
  // end:fork

  // listing:loop
  task automatic three_in_a_loop();
    int started[$];

    for (int i = 0; i < 3; i++) begin
      automatic int mine = i;
      fork
        begin
          #1ns;
          started.push_back(mine);
        end
      join_none
    end
    wait fork;
    $display("%0t: started %p", $time, started);
    started.sort();
    assert (started == '{0, 1, 2})
    else $error("a process did not keep its own number");
  endtask
  // end:loop

  // listing:event
  event ring;
  bit seen, heard;

  task automatic bell();
    fork
      ->ring;
      begin
        wait (ring.triggered);
        seen = 1'b1;
      end
    join
    fork
      begin
        @(ring);
        heard = 1'b1;
      end
      #20ns;
    join_any
    disable fork;
    $display("%0t: seen %b, heard %b", $time, seen, heard);
    assert (seen && !heard)
    else $error("the event did not behave as expected");
  endtask
  // end:event

  // listing:mailbox
  task automatic post();
    mailbox #(int) box;
    int letter;

    box = new(2);
    fork
      for (int n = 1; n <= 4; n++) begin
        box.put(n);
        $display("%0t: put %0d", $time, n);
      end
      repeat (4) begin
        #10ns;
        box.get(letter);
        $display("%0t: got %0d", $time, letter);
      end
    join
    assert (letter == 4 && box.num() == 0)
    else $error("a letter was lost");
  endtask
  // end:mailbox

  // listing:semaphore
  task automatic one_at_a_time(input semaphore key, input string name);
    key.get();
    $display("%0t: %s begins", $time, name);
    #10ns;
    $display("%0t: %s ends", $time, name);
    key.put();
  endtask

  task automatic shared();
    semaphore key;
    realtime  start;

    key   = new(1);
    start = $realtime;
    fork
      one_at_a_time(key, "first");
      one_at_a_time(key, "second");
    join
    assert ($realtime - start == 20ns)
    else $error("the two overlapped");
  endtask
  // end:semaphore

  initial begin
    $timeformat(-9, 0, " ns");
    three_joins();
    three_in_a_loop();
    bell();
    post();
    shared();
    $display("pass: the processes ran as described");
    $finish;
  end
endmodule
