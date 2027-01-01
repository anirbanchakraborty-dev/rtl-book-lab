-- Two traps of the random numbers of VHDL: rounding and neighboring seeds.
library ieee;
use ieee.math_real.all;

entity uniform_demo is
end entity;

architecture test of uniform_demo is
begin
  process
    variable seed1, seed2 : positive := 1;
    variable x : real;
    variable rounded, cut : integer_vector(0 to 3) := (others => 0);
  begin
    -- listing:rounding
    for i in 1 to 6000 loop
      uniform(seed1, seed2, x);
      rounded(integer(x * 3.0)) := rounded(integer(x * 3.0)) + 1;
      cut(integer(floor(x * 4.0))) := cut(integer(floor(x * 4.0))) + 1;
    end loop;
    -- end:rounding
    for n in 0 to 3 loop
      report to_string(n) & ": rounded " & to_string(rounded(n)) & ", cut " & to_string(cut(n));
    end loop;
    -- listing:seeds
    for seed in 1 to 4 loop
      seed1 := seed;
      seed2 := 1;
      uniform(seed1, seed2, x);
      report "seed " & to_string(seed) & ", first number " & to_string(x, 6);
    end loop;
    -- end:seeds
    for seed in 1 to 4 loop
      seed1 := seed;
      seed2 := 1;
      for i in 1 to 5 loop
        uniform(seed1, seed2, x);
      end loop;
      report "seed " & to_string(seed) & ", fifth number " & to_string(x, 6);
    end loop;
    report "pass: the numbers are printed";
    std.env.finish;
  end process;
end architecture;
