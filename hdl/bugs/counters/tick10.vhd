library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tick10 is
  port (
    clk  : in  std_logic;
    rst  : in  std_logic;
    tick : out std_logic
  );
end entity;

architecture rtl of tick10 is
  constant LAST  : unsigned(3 downto 0) := to_unsigned(10, 4);
  signal   count : unsigned(3 downto 0);
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' or count = LAST then
        count <= (others => '0');
      else
        count <= count + 1;
      end if;
    end if;
  end process;

  tick <= '1' when count = LAST else '0';

end architecture;
