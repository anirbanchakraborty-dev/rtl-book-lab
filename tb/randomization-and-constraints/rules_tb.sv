module rules_tb;
  localparam int DRAWS = 2000;

  // listing:tied
  class tied;
    rand bit on;
    rand bit [3:0] level;

    constraint off_is_zero {on == 0 -> level == 0;}
  endclass

  class tied_on_first extends tied;
    constraint order {solve on before level;}
  endclass
  // end:tied

  // listing:weights
  class operand;
    rand bit [7:0] value;

    constraint corners {
      value dist {
        0         := 1,
        255       := 1,
        [1 : 254] :/ 2
      };
    }
  endclass
  // end:weights

  // listing:deck
  class deck;
    randc bit [2:0] card;
  endclass
  // end:deck

  // listing:count
  task automatic count_draws();
    tied          free = new();
    tied_on_first first = new();
    operand       number = new();
    int           free_on = 0;
    int           first_on = 0;
    int           corners = 0;

    repeat (DRAWS) begin
      if (free.randomize() == 0) $fatal(1, "free has no solution");
      if (first.randomize() == 0) $fatal(1, "first has no solution");
      if (number.randomize() == 0) $fatal(1, "number has no solution");
      free_on += int'(free.on);
      first_on += int'(first.on);
      corners += int'(number.value inside {0, 255});
    end
    $display("on in %0d of %0d draws, with on solved first in %0d", free_on, DRAWS, first_on);
    $display("0 or 255 in %0d of %0d draws", corners, DRAWS);
  endtask
  // end:count

  // listing:contradiction
  task automatic contradict();
    tied t = new();
    int  ok;

    ok = t.randomize() with {level == 9;};
    $display("level 9:           returns %0d, on %b, level %0d", ok, t.on, t.level);
    ok = t.randomize() with {
      level == 5;
      on == 0;
    };
    $display("level 5 while off: returns %0d, on %b, level %0d", ok, t.on, t.level);
    assert (ok == 0 && t.level == 9)
    else $error("a contradiction must change nothing");

    t.off_is_zero.constraint_mode(0);
    ok = t.randomize() with {
      level == 5;
      on == 0;
    };
    $display("rule switched off: returns %0d, on %b, level %0d", ok, t.on, t.level);
    assert (ok == 1)
    else $error("nothing forbids this any more");
  endtask
  // end:contradiction

  // listing:deal
  task automatic deal();
    deck       d = new();
    bit  [7:0] seen;

    repeat (2) begin
      seen = '0;
      repeat (8) begin
        if (d.randomize() == 0) $fatal(1, "the deck is broken");
        $write("%0d ", d.card);
        seen[d.card] = 1'b1;
      end
      $display;
      assert (seen == '1)
      else $error("a card came twice before all had come");
    end
  endtask
  // end:deal

  initial begin
    count_draws();
    contradict();
    deal();
    $display("pass: the rules were kept");
    $finish;
  end
endmodule
