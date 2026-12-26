package phases;
  // listing:phase
  typedef enum bit [1:0] {
    FILL,
    DRAIN,
    EVEN
  } kind_t;

  class phase;
    rand kind_t kind;
    rand bit [5:0] clocks;
    rand bit [6:0] offer;
    rand bit [6:0] take;

    constraint legal {
      clocks inside {[8 : 40]};
      offer <= 100;
      take <= 100;
    }

    constraint mix {
      kind dist {
        FILL  := 2,
        DRAIN := 2,
        EVEN  := 1
      };
    }

    constraint shape {
      kind == FILL -> offer >= take + 40;
      kind == DRAIN -> take >= offer + 40;
      kind == EVEN -> offer == take;
    }

    function string text();
      return $sformatf("%s for %0d clocks, offer %0d, take %0d", kind.name(), clocks, offer, take);
    endfunction
  endclass
  // end:phase
endpackage
