-- Filling a table of 18 cases: by chance, and by drawing only among the cases that are still missing.
library ieee;
use ieee.math_real.all;

entity aim_at_holes is
end entity;

architecture sim of aim_at_holes is

  -- listing:table
  type class_t is (zero, middle, top);
  type hits_t is array (boolean, class_t, class_t) of natural;

  impure function empty_bins (hits : hits_t) return natural is
    variable empty : natural := 0;
  begin
    for times in hits'range(1) loop
      for a in hits'range(2) loop
        for b in hits'range(3) loop
          if hits(times, a, b) = 0 then
            empty := empty + 1;
          end if;
        end loop;
      end loop;
    end loop;
    return empty;
  end function;
  -- end:table

begin

  process
    variable seed1, seed2 : positive := 7;
    variable hits         : hits_t;
    variable drawn        : natural;
    variable place        : natural;
    variable x            : real;

    impure function byte_class return class_t is
    begin
      uniform(seed1, seed2, x);
      case integer(floor(x * 256.0)) is
        when 0 => return zero;
        when 255 => return top;
        when others => return middle;
      end case;
    end function;

    impure function coin return boolean is
    begin
      uniform(seed1, seed2, x);
      return x < 0.5;
    end function;
  begin
    -- listing:chance
    hits  := (others => (others => (others => 0)));
    drawn := 0;
    while empty_bins(hits) > 0 and drawn < 2000 loop
      hits(coin, byte_class, byte_class) := 1;
      drawn := drawn + 1;
    end loop;
    report "by chance: " & integer'image(empty_bins(hits)) & " of 18 cases missing after "
      & integer'image(drawn) & " draws";
    -- end:chance

    -- listing:aimed
    hits  := (others => (others => (others => 0)));
    drawn := 0;
    while empty_bins(hits) > 0 loop
      uniform(seed1, seed2, x);
      place := integer(floor(x * real(empty_bins(hits))));  -- which of the empty cases is taken
      search : for times in hits'range(1) loop
        for a in hits'range(2) loop
          for b in hits'range(3) loop
            if hits(times, a, b) = 0 then
              if place = 0 then
                hits(times, a, b) := 1;
                exit search;
              end if;
              place := place - 1;
            end if;
          end loop;
        end loop;
      end loop;
      drawn := drawn + 1;
    end loop;
    report "aimed: all 18 cases after " & integer'image(drawn) & " draws";
    assert drawn = 18 report "an aimed draw missed" severity failure;
    -- end:aimed
    report "pass";
    wait;
  end process;

end architecture;
