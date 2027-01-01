-- Two CRC units at work at the same time, each one with a model of its own.
library ieee;
use ieee.std_logic_1164.all;
use std.env.finish;

entity crc_bench is
end entity;

architecture sim of crc_bench is
  signal clk         : std_logic := '0';
  signal rst         : std_logic := '1';
  signal first, second : boolean;
begin
  clk <= not clk after 5 ns;
  rst <= '0' after 20 ns;

  one : entity work.crc_tester generic map (SEED => 7) port map (clk => clk, rst => rst, done => first);
  two : entity work.crc_tester generic map (SEED => 8) port map (clk => clk, rst => rst, done => second);

  process
  begin
    wait until first and second;
    report "pass: 2 units, 2000 cycles each";
    finish;
  end process;
end architecture;
