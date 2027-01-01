-- Planted bug: only four bits of the counter count, which is enough for every divisor up to 16.
-- Sixteen ticks for each bit: one tick after every `divisor` clock cycles.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity uart_ticks is
  port (
    clk     : in  std_logic;
    rst     : in  std_logic;
    divisor : in  unsigned(15 downto 0);
    tick    : out std_logic
  );
end entity;

architecture rtl of uart_ticks is
  signal count : unsigned(15 downto 0);
begin

  tick <= '1' when resize(count, 17) + 1 >= divisor else '0';

  -- listing:short
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' or tick = '1' then
        count <= (others => '0');
      else
        count(3 downto 0) <= count(3 downto 0) + 1;
      end if;
    end if;
  end process;
  -- end:short

end architecture;
