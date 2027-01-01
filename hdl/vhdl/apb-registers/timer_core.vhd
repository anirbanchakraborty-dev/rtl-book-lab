-- The timer itself: counts down from the period to zero, says so, and starts again.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity timer_core is
  port (
    clk    : in  std_logic;
    rst    : in  std_logic;
    enable : in  std_logic;
    period : in  unsigned(15 downto 0);
    count  : out unsigned(15 downto 0);
    expire : out std_logic
  );
end entity;

architecture rtl of timer_core is
begin

  -- listing:core
  expire <= '1' when enable = '1' and count = 0 else '0';

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        count <= (others => '1');
      elsif enable = '0' or expire = '1' then
        count <= period;
      else
        count <= count - 1;
      end if;
    end if;
  end process;
  -- end:core

end architecture;
