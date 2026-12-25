-- Adds STEP to its input and keeps the sum for one cycle.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity step is
  generic (
    WIDTH : positive := 8;
    STEP  : natural  := 1
  );
  port (
    clk : in  std_logic;
    a   : in  std_logic_vector(WIDTH - 1 downto 0);
    y   : out std_logic_vector(WIDTH - 1 downto 0)
  );
end entity;

architecture rtl of step is
begin
  process (clk)
  begin
    if rising_edge(clk) then
      y <= std_logic_vector(unsigned(a) + STEP);
    end if;
  end process;
end architecture;
