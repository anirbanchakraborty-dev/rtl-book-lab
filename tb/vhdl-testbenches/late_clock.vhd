-- One register sees the clock directly, the other through one more assignment.
library ieee;
use ieee.std_logic_1164.all;
use std.env.finish;

entity late_clock is
end entity;

architecture test of late_clock is
  -- listing:trap
  signal clk, clk_copy : std_logic := '0';
  signal d, direct, through_copy : std_logic := '0';
begin
  clk      <= not clk after 5 ns;
  clk_copy <= clk;

  direct       <= d when rising_edge(clk);
  through_copy <= d when rising_edge(clk_copy);

  stimulus : process
  begin
    wait until rising_edge(clk);
    d <= '1';
    wait for 1 ns;
    report "direct = " & to_string(direct) & ", through the copy = " & to_string(through_copy);
    -- end:trap
    assert direct = '0' and through_copy = '1' report "another order of the delta cycles" severity failure;
    report "pass: the copy of the clock is one delta cycle late";
    finish;
  end process;
end architecture;
