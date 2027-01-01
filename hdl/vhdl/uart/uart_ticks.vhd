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

  -- listing:ticks
  tick <= '1' when resize(count, 17) + 1 >= divisor else '0';

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' or tick = '1' then
        count <= (others => '0');
      else
        count <= count + 1;
      end if;
    end if;
  end process;
  -- end:ticks

end architecture;
