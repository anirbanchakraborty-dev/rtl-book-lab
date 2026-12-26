package fifo_coverage;
  import phases::*;

  class fifo_cover;
    // listing:moves
    covergroup moves with function sample (int words, bit enters, bit leaves);
      option.per_instance = 1;
      level: coverpoint words {bins empty = {0}; bins some = {[1 : 7]}; bins full = {8};}
      entering: coverpoint enters {bins no = {0}; bins yes = {1};}
      leaving: coverpoint leaves {bins no = {0}; bins yes = {1};}
      move: cross level, entering, leaving{
        illegal_bins from_empty = binsof (level.empty) && binsof (leaving.yes);
        illegal_bins into_full = binsof (level.full) && binsof (entering.yes);
      }
      turn: coverpoint words {bins at_empty = (1 => 0 => 1); bins at_full = (7 => 8 => 7);}
    endgroup
    // end:moves

    // listing:rates
    covergroup rates with function sample (phase p);
      option.per_instance = 1;
      offer: coverpoint p.offer {bins none = {0}; bins some = {[1 : 99]}; bins every = {100};}
      take: coverpoint p.take {bins none = {0}; bins some = {[1 : 99]}; bins every = {100};}
      pair: cross offer, take;
    endgroup
    // end:rates

    function new();
      moves = new();
      rates = new();
    endfunction
  endclass

  // listing:edges
  class edge_phase extends phase;
    constraint edges {
      offer dist {
        0 := 1,
        [1 : 99] :/ 1,
        100 := 1
      };
      take dist {
        0 := 1,
        [1 : 99] :/ 1,
        100 := 1
      };
    }
  endclass
  // end:edges
endpackage
