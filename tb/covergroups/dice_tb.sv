module dice_tb;
  typedef bit [2:0] die_t;

  // listing:group
  covergroup throws with function sample (die_t red, die_t blue);
    option.per_instance = 1;
    red_die: coverpoint red {bins face[] = {[1 : 6]}; illegal_bins no_face = default;}
    blue_die: coverpoint blue {bins face[] = {[1 : 6]}; illegal_bins no_face = default;}
    total: coverpoint int'(red) + int'(blue) {
      bins low = {[2 : 6]}; bins seven = {7}; bins high = {[8 : 12]};
    }
    sixes: coverpoint red {bins two_in_a_row = (6 => 6);}
    both: cross red_die, blue_die;
  endgroup
  // end:group

  // listing:throw
  initial begin
    static throws seen = new();
    die_t red, blue;
    int full;

    for (int n = 1; n <= 400; n++) begin
      red  = die_t'($urandom_range(6, 1));
      blue = die_t'($urandom_range(6, 1));
      seen.sample(red, blue);
      if (n inside {1, 10, 36, 100, 200, 400})
        $display(
            "%3d throws: red %5.1f, total %5.1f, both %5.1f, all %5.1f",
            n,
            seen.red_die.get_inst_coverage(),
            seen.total.get_inst_coverage(),
            seen.both.get_inst_coverage(),
            seen.get_inst_coverage()
        );
      if (full == 0 && seen.both.get_inst_coverage() == 100.0) full = n;
    end
    // end:throw
    assert (full > 0)
    else $error("some pair of faces never came");
    $display("pass: all 36 pairs were seen after %0d throws", full);
    $finish;
  end
endmodule
